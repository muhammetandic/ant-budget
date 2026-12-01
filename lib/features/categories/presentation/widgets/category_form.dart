import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/presentation/choice_switch.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/presentation/form_sheet_scaffold.dart';
import 'package:ant_budget/core/presentation/primary_action_button.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/domain/usecases/save_category_usecase.dart';
import 'package:ant_budget/features/categories/presentation/category_label.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_style_fields.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The category form: name, icon and colour, saved through a use case.
///
/// Only "did the form produce a value" is decided here; whether the name is
/// usable is decided by `SaveCategoryUseCase`, whose failure is rendered below.
class CategoryForm extends ConsumerStatefulWidget {
  const CategoryForm({super.key, this.category});

  /// Category being edited; `null` creates a new one.
  final Category? category;

  @override
  ConsumerState<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryForm> {
  late final TextEditingController _name;
  late CategoryIcon _icon;
  late int _color;
  late TransactionKind _kind;
  bool _prefilled = false;
  // Store the prefill display value (localized label) to detect real edits
  // vs locale changes.
  String? _prefillDisplayValue;
  // Track if the user has edited the name field.
  bool _nameEdited = false;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _name = TextEditingController();
    _icon = category?.icon ?? CategoryIconField.initialIcon;
    _color = category?.colorValue ?? CategoryColorField.initialColor;
    _kind = category?.kind ?? TransactionKind.expense;
    // Track edits to detect if user actually changed the name.
    // Reset if user reverts to the original prefill value.
    _name.addListener(() {
      if (!_prefilled || _prefillDisplayValue == null) return;
      _nameEdited = _name.text != _prefillDisplayValue;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ships-with-the-app categories start from their translated label; `_save`
    // keeps the stored English name unless the user actually edits it.
    if (!_prefilled && widget.category != null) {
      _prefillDisplayValue = categoryLabel(context.l10n, widget.category!);
      _name.text = _prefillDisplayValue!;
      _prefilled = true;
      _nameEdited = false; // Reset on prefill (e.g., locale change).
    }
  }

  @override
  void dispose() {
    _name.removeListener(() {}); // Clear listener to avoid leaks.
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final existing = widget.category;
    // If the user never edited the name field (kept the prefilled localized
    // label), keep the original canonical name. This prevents locale changes
    // between open and save from corrupting the stored name.
    final keptName = existing != null && !_nameEdited;

    setState(() {
      _saving = true;
      _error = null;
    });

    final result = await ref.read(saveCategoryUseCaseProvider)(
      Category(
        id: existing?.id,
        name: keptName ? existing.name : _name.text,
        icon: _icon,
        colorValue: _color,
        isDefault: existing?.isDefault ?? false,
        kind: _kind,
      ),
    );
    if (!mounted) return;

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    result.fold(
      (failure) => setState(() {
        _saving = false;
        _error = failureMessageOf(context, failure);
      }),
      (_) {
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(l10n.categorySaved)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.titleSmall;

    return FormSheetScaffold(
      title: widget.category == null
          ? l10n.categoryNewTitle
          : l10n.categoryEditTitle,
      actions: [
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.actionCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      footer: PrimaryActionButton(
        label: l10n.actionSave,
        onPressed: _save,
        loading: _saving,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: widget.category == null,
            maxLength: SaveCategoryUseCase.maxNameLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l10n.fieldCategoryName,
              errorText: _error,
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.fieldCategoryKind, style: labelStyle),
          const SizedBox(height: 8),
          ChoiceSwitch<TransactionKind>(
            options: [
              ChoiceOption(
                value: TransactionKind.expense,
                icon: Icons.arrow_upward,
                label: l10n.transactionKindExpense,
              ),
              ChoiceOption(
                value: TransactionKind.income,
                icon: Icons.arrow_downward,
                label: l10n.transactionKindIncome,
              ),
            ],
            selected: _kind,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
          const SizedBox(height: 16),
          _StylePanel(
            label: l10n.fieldCategoryIcon,
            child: CategoryIconField(
              icon: _icon,
              color: _color,
              onChanged: (icon) => setState(() => _icon = icon),
            ),
          ),
          const SizedBox(height: 12),
          _StylePanel(
            label: l10n.fieldCategoryColor,
            child: CategoryColorField(
              color: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
          ),
        ],
      ),
    );
  }
}

class _StylePanel extends StatelessWidget {
  const _StylePanel({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
