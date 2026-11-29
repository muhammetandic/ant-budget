import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/budget/domain/values/budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/transactions/domain/values/monthly_totals.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Lime hero of the overview: available balance and this month's cash flow.
class MonthlyOverviewCard extends ConsumerWidget {
  const MonthlyOverviewCard({super.key, required this.period});

  final YearMonth period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(budgetSummaryProvider(period));
    final totals = ref.watch(monthlyTotalsProvider(period));

    if (budget.isLoading || totals.isLoading) {
      return const Card(
        child: SizedBox(
          height: 180,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (budget.hasError) return Card(child: FailureView(error: budget.error!));
    if (totals.hasError) return Card(child: FailureView(error: totals.error!));

    return _OverviewContent(
      summary: budget.requireValue,
      totals: totals.requireValue,
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({required this.summary, required this.totals});

  final BudgetSummary summary;
  final MonthlyTotals totals;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final l10n = context.l10n;
    final language = l10n.localeName;
    String format(Money money) =>
        MoneyFormatter.format(money, languageCode: language);
    final heroLabel = summary.hasLimit
        ? l10n.dashboardRemainingBudget
        : l10n.dashboardTotalSpending;
    final heroAmount = summary.hasLimit ? summary.remaining : summary.spent;

    return Card(
      color: palette.accent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -95,
            child: _HeroRings(color: palette.accentInk),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heroLabel,
                  style: TextStyle(
                    color: palette.accentInk.withValues(alpha: 0.75),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  format(heroAmount),
                  key: const Key('heroAmount'),
                  style: TextStyle(
                    color: palette.accentInk,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                if (summary.hasLimit) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: summary.usage.clamp(0.0, 1.0).toDouble(),
                      minHeight: 6,
                      color: palette.accentInk,
                      backgroundColor: palette.accentInk.withValues(
                        alpha: 0.16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${l10n.budgetUsedPercent((summary.usage * 100).round())}'
                            ' · ${format(summary.spent)} / ${format(summary.limit!)}',
                            key: const Key('heroBudgetNote'),
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              color: palette.accentInk.withValues(alpha: 0.78),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.budgetNoneSet,
                          key: const Key('heroBudgetNote'),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: palette.accentInk.withValues(alpha: 0.78),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: palette.accentInk.withValues(alpha: 0.17),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _Metric(
                        label: l10n.summaryIncome,
                        value: format(totals.income),
                        color: palette.positive,
                        ink: palette.accentInk,
                      ),
                      _Metric(
                        label: l10n.summaryExpenses,
                        value: format(totals.expenses),
                        color: palette.negative,
                        ink: palette.accentInk,
                      ),
                      _Metric(
                        label: l10n.summaryBalance,
                        value: format(totals.balance),
                        color: palette.info,
                        ink: palette.accentInk,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroRings extends StatelessWidget {
  const _HeroRings({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    height: 230,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.04),
            spreadRadius: 22,
          ),
          BoxShadow(
            color: color.withValues(alpha: 0.03),
            spreadRadius: 50,
          ),
        ],
      ),
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
    required this.ink,
  });

  final String label;
  final String value;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: ink.withValues(alpha: 0.72),
                fontSize: 9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
