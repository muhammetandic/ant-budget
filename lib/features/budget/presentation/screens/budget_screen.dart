import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/presentation/screen_header.dart';
import 'package:ant_budget/features/budget/presentation/widgets/budget_progress_card.dart';
import 'package:ant_budget/features/budget/presentation/widgets/category_budget_list.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/month_switcher.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Budget health of the selected month: hero and category limits.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final l10n = context.l10n;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          ScreenHeader(
            eyebrow: AppConfig.appName,
            title: l10n.budgetTitle,
            actions: const [MonthSwitcher()],
          ),
          BudgetProgressCard(period: month),
          const SizedBox(height: 12),
          CategoryBudgetList(period: month),
        ],
      ),
    );
  }
}
