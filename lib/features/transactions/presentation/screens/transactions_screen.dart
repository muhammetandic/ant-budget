import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/presentation/screen_header.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/dashboard_add_menu.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/month_switcher.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_list.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_summary_card.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Full history of the selected month with day headings and swipe-to-delete.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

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
            title: l10n.transactionsTitle,
            actions: const [MonthSwitcher()],
          ),
          TransactionSummaryCard(period: month),
          const SizedBox(height: 12),
          PanelCard(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: TransactionList(
              period: month,
              groupByDay: true,
              shrinkWrap: true,
              enableSwipeToDelete: true,
            ),
          ),
        ],
      ),
      floatingActionButton: const DashboardAddMenu(),
    );
  }
}
