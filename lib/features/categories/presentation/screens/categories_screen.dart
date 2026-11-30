import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/widgets/empty_state.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_form_sheet.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_list_tile.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_summary_card.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Management of the categories transactions are filed under.
///
/// Every write goes through a use case, so this screen only routes events:
/// [categoriesProvider] and [categoryUsageProvider] bring the data back.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);
    final usage = ref.watch(categoryUsageProvider).value ?? const <int, int>{};

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppConfig.appName,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  l10n.categoriesTitle,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
      ),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => FailureView(error: error),
        data: (items) {
          final expenses = items
              .where((category) => category.kind == TransactionKind.expense)
              .length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
            children: [
              CategorySummaryCard(
                totalLabel: l10n.categoriesTotal,
                expenseLabel: l10n.categoriesExpenseCount,
                incomeLabel: l10n.categoriesIncomeCount,
                total: items.length,
                expenses: expenses,
                income: items.length - expenses,
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.category_outlined,
                  message: l10n.categoriesEmpty,
                )
              else
                for (final category in items) ...[
                  CategoryListTile(
                    category: category,
                    usageCount: usage[category.id] ?? 0,
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CategoryFormSheet.show(context),
        tooltip: l10n.categoriesAddTooltip,
        icon: const Icon(Icons.add),
        label: Text(l10n.actionAdd),
      ),
    );
  }
}
