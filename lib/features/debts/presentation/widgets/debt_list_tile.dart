import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/features/debts/domain/entities/debt_entry.dart';
import 'package:ant_budget/features/debts/presentation/providers/debt_providers.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_form_sheet.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// One row in the debts and claims list.
class DebtListTile extends ConsumerWidget {
  const DebtListTile({super.key, required this.entry});

  final DebtEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = context.designPalette;
    final l10n = context.l10n;
    final language = l10n.localeName;

    final isClaim = entry.isClaim;
    final primaryColor = isClaim ? palette.positive : palette.negative;
    final formattedAmount = MoneyFormatter.format(
      entry.amount,
      languageCode: language,
    );
    final settledColor = palette.muted;
    final valueColor = entry.isSettled ? settledColor : primaryColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => DebtFormSheet.show(context, entry: entry),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: valueColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isClaim ? Icons.call_received : Icons.call_made,
                  color: valueColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.person,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: entry.isSettled
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: entry.isSettled ? settledColor : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${isClaim ? '+' : '-'}$formattedAmount',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: valueColor,
                              fontWeight: FontWeight.w700,
                              decoration: entry.isSettled
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormatter.short(
                              entry.dueDate,
                              languageCode: language,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: entry.isSettled
                                ? palette.raised
                                : primaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            entry.isSettled
                                ? l10n.debtSettled
                                : l10n.debtPending,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: entry.isSettled
                                  ? settledColor
                                  : primaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        _SettleToggleButton(
                          entry: entry,
                          palette: palette,
                          l10n: l10n,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Debounced toggle button for marking a debt/claim as settled or pending.
/// Maintains its own `_toggling` state to ignore rapid taps.
class _SettleToggleButton extends StatefulWidget {
  const _SettleToggleButton({
    required this.entry,
    required this.palette,
    required this.l10n,
  });

  final DebtEntry entry;
  final AppPalette palette;
  final AppLocalizations l10n;

  @override
  State<_SettleToggleButton> createState() => _SettleToggleButtonState();
}

class _SettleToggleButtonState extends State<_SettleToggleButton> {
  bool _toggling = false;

  Future<void> _toggle(WidgetRef ref) async {
    if (_toggling) return;
    final id = widget.entry.id;
    if (id == null) return;
    setState(() => _toggling = true);
    final result = await ref.read(
      toggleDebtSettledUseCaseProvider,
    )(id, !widget.entry.isSettled);
    if (!mounted) return;
    setState(() => _toggling = false);
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failureMessageOf(context, failure),
          ),
        ),
      ),
      (_) => null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final palette = widget.palette;
    final l10n = widget.l10n;
    return Consumer(
      builder: (context, ref, _) => SizedBox(
        width: 28,
        height: 28,
        child: IconButton(
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          tooltip: entry.isSettled
              ? l10n.debtMarkPending
              : l10n.debtMarkSettled,
          icon: Icon(
            entry.isSettled
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            size: 18,
            color: entry.isSettled ? palette.positive : palette.muted,
          ),
          onPressed: _toggling ? null : () => _toggle(ref),
        ),
      ),
    );
  }
}