import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/presentation/choice_switch.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/presentation/form_sheet_scaffold.dart';
import 'package:ant_budget/core/presentation/primary_action_button.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/amount_input_parser.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/debt_type.dart';
import 'package:ant_budget/features/debts/domain/entities/debt_entry.dart';
import 'package:ant_budget/features/debts/presentation/providers/debt_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Modal bottom sheet for creating or editing a debt/claim.
class DebtFormSheet extends ConsumerStatefulWidget {
  const DebtFormSheet({super.key, this.entry});

  final DebtEntry? entry;

  static Future<void> show(BuildContext context, {DebtEntry? entry}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => DebtFormSheet(entry: entry),
      );

  @override
  ConsumerState<DebtFormSheet> createState() => _DebtFormSheetState();
}

class _DebtFormSheetState extends ConsumerState<DebtFormSheet> {
  late final TextEditingController _personController;
  late final TextEditingController _amountController;
  late DebtType _type;
  late DateTime _date;
  late bool _isSettled;
  String? _error;
  bool _saving = false;
  bool _deleting = false;
  bool _prefilledAmount = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _personController = TextEditingController(text: entry?.person ?? '');
    _amountController = TextEditingController();
    _type = entry?.type ?? DebtType.claim;
    _date = entry?.dueDate ?? DateTime.now();
    _isSettled = entry?.isSettled ?? false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Amount separators follow the active language, which is known here rather
    // than in initState (the same pattern as the other money forms).
    if (_prefilledAmount) return;
    _prefilledAmount = true;
    final entry = widget.entry;
    if (entry == null) return;
    _amountController.text = MoneyFormatter.formatMinorUnits(
      entry.amount.minorUnits,
      Currency.only,
      languageCode: context.l10n.localeName,
    );
  }

  @override
  void dispose() {
    _personController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (_saving || _deleting) return;
    final person = _personController.text.trim();
    final amount = AmountInputParser.tryParse(
      _amountController.text,
      currency: Currency.only,
    );

    if (person.isEmpty) {
      setState(() => _error = context.l10n.errorPersonEmpty);
      return;
    }
    if (amount == null || !amount.isPositive) {
      setState(() => _error = context.l10n.errorAmountNotPositive);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final entry = DebtEntry(
      id: widget.entry?.id,
      person: person,
      amount: amount,
      type: _type,
      dueDate: _date,
      isSettled: _isSettled,
      createdAt: widget.entry?.createdAt,
    );

    final result = await ref.read(saveDebtUseCaseProvider)(entry);
    if (!mounted) return;

    result.fold((failure) {
      setState(() {
        _saving = false;
        _error = failureMessageOf(context, failure);
      });
    }, (id) => Navigator.of(context).pop());
  }

  Future<void> _delete() async {
    final entry = widget.entry;
    final id = entry?.id;
    if (id == null || _deleting || _saving) return;

    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.debtsDeleteTitle),
        content: Text(l10n.debtsDeleteConfirm(entry!.person)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      final result = await ref.read(deleteDebtUseCaseProvider)(id);
      if (!mounted) return;
      result.fold((failure) {
        setState(() {
          _deleting = false;
          _error = failureMessageOf(context, failure);
        });
      }, (_) => Navigator.of(context).pop());
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.designPalette;
    final l10n = context.l10n;
    final isEditing = widget.entry != null;

    return FormSheetScaffold(
      title: isEditing ? l10n.debtsEditTitle : l10n.debtsAddTitle,
      actions: [
        if (isEditing)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.actionDelete,
            onPressed: _saving || _deleting ? null : _delete,
          ),
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.actionCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      footer: PrimaryActionButton(
        label: l10n.actionSave,
        onPressed: _save,
        loading: _saving || _deleting,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceSwitch<DebtType>(
            options: [
              ChoiceOption(
                value: DebtType.claim,
                icon: Icons.call_received,
                label: l10n.debtTypeClaim,
              ),
              ChoiceOption(
                value: DebtType.debt,
                icon: Icons.call_made,
                label: l10n.debtTypeDebt,
              ),
            ],
            selected: _type,
            onChanged: (type) => setState(() => _type = type),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _personController,
            decoration: InputDecoration(
              labelText: l10n.fieldPerson,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            decoration: InputDecoration(
              labelText: l10n.fieldAmountWithSymbol(Currency.only.symbol),
              prefixIcon: const Icon(Icons.attach_money),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.calendar_today_outlined, color: palette.muted),
            title: Text(l10n.fieldDate),
            subtitle: Text(
              DateFormatter.short(_date, languageCode: l10n.localeName),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          if (isEditing) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.debtSettled),
              value: _isSettled,
              onChanged: (val) => setState(() => _isSettled = val),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.negative,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
