import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/budget/presentation/widgets/category_budget_sheet.dart';
import 'package:ant_budget/features/budget/presentation/widgets/category_budget_tile.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The month's category budgets in a panel with an "add" control.
///
/// The list only subscribes and renders; the read model is assembled by
/// `WatchCategoryBudgetsUseCase`, and labels come from `categoryIndexProvider`.
class CategoryBudgetList extends ConsumerWidget {
  const CategoryBudgetList({super.key, required this.period});

  final YearMonth period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(categoryBudgetsProvider(period));
    final categories = ref.watch(categoryIndexProvider);
    final l10n = context.l10n;
    final palette = context.designPalette;

    return PanelCard(
      title: l10n.budgetByCategory,
      subtitle: l10n.budgetCategorySubtitle,
      action: IconButton(
        onPressed: () => CategoryBudgetSheet.show(context, period: period),
        tooltip: l10n.budgetCategoryAdd,
        icon: const Icon(Icons.add),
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: Text(
                l10n.budgetCategoryNoneSet,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.muted),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < summaries.length; index++) ...[
                CategoryBudgetTile(
                  summary: summaries[index],
                  category: categories[summaries[index].categoryId],
                ),
                if (index < summaries.length - 1)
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
