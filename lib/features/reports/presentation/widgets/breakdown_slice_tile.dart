import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/features/reports/domain/values/expense_slice.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// One row of a report legend: the colour of its slice, the label, the amount,
/// the share of the month's expenses and how many transactions it covers.
///
/// The colour matches the slice in the chart above it, so the list reads as the
/// legend of the graph rather than as a separate table.
class BreakdownSliceTile extends StatelessWidget {
  const BreakdownSliceTile({
    super.key,
    required this.label,
    required this.slice,
    required this.color,
  });

  /// Localized name of the category (or the shop name) this row stands for.
  final String label;

  final ExpenseSlice slice;

  /// Colour of the slice in the chart.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final amount = MoneyFormatter.format(
      slice.amount,
      languageCode: l10n.localeName,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.reportsTransactions(slice.transactions),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: slice.share.clamp(0.0, 1.0).toDouble(),
                    minHeight: 5,
                    color: color,
                    backgroundColor: palette.line,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.reportsShare(slice.sharePercent),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
