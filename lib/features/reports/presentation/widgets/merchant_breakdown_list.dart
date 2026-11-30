import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/features/reports/domain/values/expense_slice.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Ranked horizontal bars: one row per shop, largest first.
///
/// Bars are scaled against the largest shop of the month rather than against
/// the total, so the biggest spender is easy to spot; the printed share keeps
/// each row's weight of the whole month honest.
class MerchantBreakdownList extends StatelessWidget {
  const MerchantBreakdownList({super.key, required this.slices});

  final List<ExpenseSlice> slices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (slices.isEmpty) {
      final palette = context.designPalette;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          l10n.reportsNoMerchants,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: palette.muted),
        ),
      );
    }

    final largest = slices.first.amount.minorUnits;
    return Column(
      children: [
        for (final slice in slices)
          _MerchantBar(
            slice: slice,
            fraction: largest == 0 ? 0 : slice.amount.minorUnits / largest,
          ),
      ],
    );
  }
}

/// Label, bar and numbers of a single shop.
class _MerchantBar extends StatelessWidget {
  const _MerchantBar({required this.slice, required this.fraction});

  final ExpenseSlice slice;

  /// Width of the bar relative to the largest shop, `0..1`.
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final amount = MoneyFormatter.format(
      slice.amount,
      languageCode: l10n.localeName,
    );
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: palette.muted,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  slice.merchant ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 7,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: palette.line,
              borderRadius: BorderRadius.circular(4),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: (constraints.maxWidth * fraction).clamp(
                    0.0,
                    constraints.maxWidth,
                  ),
                  height: constraints.maxHeight,
                  child: ColoredBox(color: palette.accent),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                l10n.reportsTransactions(slice.transactions),
                style: detailStyle,
              ),
              const Spacer(),
              Text(l10n.reportsShare(slice.sharePercent), style: detailStyle),
            ],
          ),
        ],
      ),
    );
  }
}
