import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/presentation/primary_action_button.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/amount_input_parser.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/transaction_source.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/category_label.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/receipt_scan/domain/entities/scanned_receipt.dart';
import 'package:ant_budget/features/receipt_scan/presentation/providers/suggested_category.dart';
import 'package:ant_budget/features/transactions/domain/values/add_transaction_command.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Lets the user correct the parsed values and persists the receipt as a
/// transaction.
///
/// The parsed receipt is only a *proposal*: every field is editable, and saving
/// goes through the same `AddTransactionUseCase` (with
/// [TransactionSource.receiptScan]) as a hand typed entry.
class ReceiptReviewForm extends ConsumerStatefulWidget {
  const ReceiptReviewForm({
    super.key,
    required this.receipt,
    required this.imagePath,
    this.onSaved,
  });

  final ScannedReceipt receipt;
  final String imagePath;

  /// Called once the receipt has been persisted, so its photo is kept.
  final VoidCallback? onSaved;

  @override
  ConsumerState<ReceiptReviewForm> createState() => _ReceiptReviewFormState();
}

class _ReceiptReviewFormState extends ConsumerState<ReceiptReviewForm> {
  final _formKey = GlobalKey<FormState>();
  final _categoryFieldKey = GlobalKey<FormFieldState<int>>();
  late final TextEditingController _amount;
  late final TextEditingController _merchant;
  late final TextEditingController _description;

  late DateTime _date;
  int? _categoryId;
  bool _categoryChosen = false;
  bool _saving = false;
  bool _prefilledAmount = false;
  String? _error;
  // Merchant name used for category suggestion. Starts as the OCR result and
  // only updates when the user finishes editing the field (not on every keystroke).
  String _suggestionMerchant = '';
  int? _lastSuggestion;

  @override
  void initState() {
    super.initState();
    final receipt = widget.receipt;
    _amount = TextEditingController();
    _merchant = TextEditingController(text: receipt.merchantName ?? '');
    _suggestionMerchant = receipt.merchantName ?? '';
    _description = TextEditingController(text: receipt.merchantName ?? '');
    _date = receipt.purchasedAt;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The amount is rendered with the separators of the active language, which
    // is only known once the localizations are available (not in [initState]).
    if (_prefilledAmount) return;
    _prefilledAmount = true;
    _amount.text = MoneyFormatter.formatMinorUnits(
      widget.receipt.total.minorUnits,
      Currency.only,
      languageCode: context.l10n.localeName,
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    _description.dispose();
    super.dispose();
  }

  void _onMerchantEditingComplete() {
    final newMerchant = _merchant.text.trim();
    if (newMerchant != _suggestionMerchant) {
      setState(() => _suggestionMerchant = newMerchant);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _save(int? categoryId) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // All amounts are in TRY.
    final amount = AmountInputParser.tryParse(_amount.text, currency: Currency.only);
    if (amount == null || categoryId == null) {
      setState(() => _error = context.l10n.errorEnterAmountAndCategory);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final merchant = _merchant.text.trim();
    final result = await ref.read(addTransactionUseCaseProvider)(
      AddTransactionCommand(
        amount: amount,
        categoryId: categoryId,
        occurredAt: _date,
        kind: TransactionKind.expense,
        description: _description.text,
        source: TransactionSource.receiptScan,
        receiptMerchant: merchant.isEmpty ? null : merchant,
        receiptImagePath: widget.imagePath,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _error = failureMessageOf(context, failure);
        _saving = false;
      }),
      (_) {
        widget.onSaved?.call();
        context.go(AppRoutes.dashboard);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final history = ref.watch(receiptTransactionsProvider);
    // Both inputs must be ready before the form is built: the suggestion fills
    // the dropdown until the user makes an explicit choice.
    if (categories.isLoading || history.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // A history that failed to load is not worth blocking the review over; the
    // suggestion simply falls back to the shop catalogue.
    if (categories.hasError) return FailureView(error: categories.error!);
    final expenseCategories = categories.requireValue
        .where((c) => c.kind == TransactionKind.expense)
        .toList(growable: false);
    // Use the merchant name from OCR (or user's final edit) for suggestions.
    // Does NOT update on every keystroke to prevent dropdown flicker.
    final suggestion = ref.watch(
      suggestedCategoryProvider(_suggestionMerchant.isEmpty ? null : _suggestionMerchant),
    );
    final safeSuggestion = expenseCategories.any((c) => c.id == suggestion)
        ? suggestion
        : null;
    return _form(context, expenseCategories, safeSuggestion);
  }

  Widget _form(BuildContext context, List<Category> items, int? suggestion) {
    final l10n = context.l10n;
    final palette = context.designPalette;
    final language = l10n.localeName;

    // Sync form field with suggestion when user hasn't made an explicit choice.
    // Use post-frame callback to avoid setState during build.
    if (!_categoryChosen && suggestion != _lastSuggestion) {
      _lastSuggestion = suggestion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_categoryChosen) {
          _categoryFieldKey.currentState?.didChange(suggestion);
        }
      });
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: palette.raised,
                border: Border.all(color: palette.line),
              ),
              child: Image.file(
                File(widget.imagePath),
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _merchant,
            decoration: InputDecoration(labelText: l10n.fieldMerchant),
            onEditingComplete: _onMerchantEditingComplete,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.fieldTotalWithSymbol(Currency.only.symbol),
            ),
            validator: (value) =>
                AmountInputParser.tryParse(value ?? '', currency: Currency.only) ==
                    null
                ? l10n.validationEnterAmount
                : null,
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.fieldDate),
            subtitle: Text(DateFormatter.short(_date, languageCode: language)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _pickDate,
          ),
          DropdownButtonFormField<int>(
            key: _categoryFieldKey,
            // initialValue only used on first build; subsequent updates via didChange.
            initialValue: _categoryChosen ? _categoryId : suggestion,
            decoration: InputDecoration(labelText: l10n.fieldCategory),
            items: [
              for (final category in items)
                DropdownMenuItem<int>(
                  value: category.id,
                  child: Text(categoryLabel(l10n, category)),
                ),
            ],
            onChanged: (id) => setState(() {
              _categoryId = id;
              _categoryChosen = true;
            }),
            validator: (value) =>
                value == null ? l10n.validationChooseCategory : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            maxLength: 160,
            decoration: InputDecoration(
              labelText: l10n.fieldDescriptionOptional,
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: TextStyle(color: palette.negative)),
            ),
          SizedBox(
            width: double.infinity,
            child: PrimaryActionButton(
              label: l10n.actionSaveTransaction,
              onPressed: () =>
                  _save(_categoryChosen ? _categoryId : suggestion),
              loading: _saving,
            ),
          ),
        ],
      ),
    );
  }
}
