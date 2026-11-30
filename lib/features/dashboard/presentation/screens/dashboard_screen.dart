import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/presentation/screen_header.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/budget_note_card.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/category_spending_card.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/dashboard_add_menu.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/monthly_overview_card.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/month_switcher.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_list.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Overview of the selected month: balance, spending and recent activity.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  /// Number of recent transactions shown before "see all".
  static const int recentCount = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = ref.watch(selectedMonthProvider);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          ScreenHeader(
            eyebrow: AppConfig.appName,
            title: l10n.navOverview,
            actions: const [MonthSwitcher()],
          ),
          MonthlyOverviewCard(period: month),
          const SizedBox(height: 12),
          CategorySpendingCard(period: month),
          const SizedBox(height: 12),
          PanelCard(
            title: l10n.dashboardRecentTransactions,
            subtitle: l10n.dashboardRecentSubtitle,
            action: TextButton(
              onPressed: () => context.go(AppRoutes.transactions),
              child: Text(l10n.actionSeeAll),
            ),
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
            child: TransactionList(
              period: month,
              shrinkWrap: true,
              limit: recentCount,
            ),
          ),
          const SizedBox(height: 12),
          BudgetNoteCard(period: month),
        ],
      ),
      floatingActionButton: const DashboardAddMenu(),
    );
  }
}
