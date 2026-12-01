import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/transactions/domain/values/monthly_totals.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Three-column income / expenses / net strip above the transaction list.
class TransactionSummaryCard extends ConsumerWidget {
  const TransactionSummaryCard({super.key, required this.period});

  final YearMonth period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(monthlyTotalsProvider(period))
        .when(
          loading: () => const Card(
            child: SizedBox(
              height: 88,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (error, _) => Card(child: FailureView(error: error)),
          data: (totals) => _Summary(totals: totals),
        );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.totals});

  final MonthlyTotals totals;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final l10n = context.l10n;
    String format(Money money) =>
        MoneyFormatter.format(money, languageCode: l10n.localeName);

    return Card(
      child: Row(
        children: [
          _SummaryItem(
            label: l10n.summaryIncome,
            value: format(totals.income),
            color: palette.positive,
          ),
          _divider(palette),
          _SummaryItem(
            label: l10n.summaryExpenses,
            value: format(totals.expenses),
            color: palette.negative,
          ),
          _divider(palette),
          _SummaryItem(
            label: l10n.summaryBalance,
            value: format(totals.balance),
            color: palette.accent,
          ),
        ],
      ),
    );
  }

  Widget _divider(AppPalette palette) =>
      Container(width: 1, height: 44, color: palette.line);
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: themeCaption(context).copyWith(color: palette.muted),
                ),
              ],
            ),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: themeValue(context)),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle themeCaption(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall ?? const TextStyle(fontSize: 11);

  TextStyle themeValue(BuildContext context) =>
      (Theme.of(context).textTheme.titleMedium ?? const TextStyle(fontSize: 18))
          .copyWith(fontWeight: FontWeight.w700, fontSize: 18);
}
