import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/budget/domain/values/budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Lime overview of [period]'s budget: limit, spending and remaining amount.
class BudgetProgressCard extends ConsumerWidget {
  const BudgetProgressCard({super.key, required this.period});

  final YearMonth period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(budgetSummaryProvider(period))
        .when(
          loading: () => const Card(
            child: SizedBox(
              height: 150,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (error, _) => Card(child: FailureView(error: error)),
          data: (summary) => _BudgetContent(summary: summary),
        );
  }
}

class _BudgetContent extends StatelessWidget {
  const _BudgetContent({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final l10n = context.l10n;
    final language = l10n.localeName;
    String format(Money money) =>
        MoneyFormatter.format(money, languageCode: language);
    final limit = summary.limit;
    final ink = palette.accentInk;
    final percent = (summary.usage * 100).round();

    return Card(
      color: palette.accent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -100,
            child: SizedBox(
              width: 210,
              height: 210,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ink.withValues(alpha: 0.13)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.budgetMonthlyBudget,
                        style: TextStyle(
                          color: ink.withValues(alpha: 0.76),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Text(
                      DateFormatter.month(
                        summary.period.start,
                        languageCode: language,
                      ),
                      style: TextStyle(
                        color: ink.withValues(alpha: 0.7),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  limit == null ? l10n.budgetNoneSet : format(limit),
                  style: TextStyle(
                    color: ink,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      l10n.summaryExpenses,
                      style: TextStyle(
                        color: ink.withValues(alpha: 0.78),
                        fontSize: 10,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      format(summary.spent),
                      style: TextStyle(
                        color: ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: summary.usage.clamp(0.0, 1.0).toDouble(),
                    minHeight: 8,
                    color: ink,
                    backgroundColor: ink.withValues(alpha: 0.16),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        limit == null
                            ? l10n.budgetNoneSet
                            : l10n.budgetUsedPercent(percent),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ink.withValues(alpha: 0.75),
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        limit == null ? '' : format(summary.remaining),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: ink.withValues(alpha: 0.75),
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
