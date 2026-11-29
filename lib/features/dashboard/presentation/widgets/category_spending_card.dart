import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/budget/presentation/widgets/category_budget_tile.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Spending by category on the overview, using the budget screen's row layout.
class CategorySpendingCard extends ConsumerWidget {
  const CategorySpendingCard({super.key, required this.period});

  /// Number of categories visible before "see all".
  static const int visibleCount = 4;

  final YearMonth period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(categoryBudgetsProvider(period));
    final categories = ref.watch(categoryIndexProvider);
    final l10n = context.l10n;
    final palette = context.designPalette;

    return PanelCard(
      title: l10n.dashboardSpendingByCategory,
      subtitle: l10n.dashboardByCategoryThisMonth,
      action: TextButton(
        onPressed: () => context.go(AppRoutes.budget),
        child: Text(l10n.actionSeeAll),
      ),
      padding: EdgeInsets.zero,
      child: budgets.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => FailureView(error: error),
        data: (summaries) {
          if (summaries.isEmpty) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                l10n.budgetCategoryNoneSet,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                ),
              ),
            );
          }

          final visible = summaries.take(visibleCount).toList(growable: false);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < visible.length; index++) ...[
                CategoryBudgetTile(
                  summary: visible[index],
                  category: categories[visible[index].categoryId],
                ),
                if (index < visible.length - 1)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: palette.line,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
