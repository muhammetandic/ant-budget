import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/presentation/choice_switch.dart';
import 'package:ant_budget/core/presentation/screen_header.dart';
import 'package:ant_budget/core/widgets/empty_state.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/reports/presentation/providers/report_providers.dart';
import 'package:ant_budget/features/reports/presentation/widgets/expense_report_list.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/month_switcher.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// One selectable expense report for the selected month.
///
/// The screen only subscribes and renders. The [selectedMonthProvider] it reads
/// is the same one that drives the overview and the transaction list, and
/// [expenseBreakdownProvider] turns every write into a fresh emission.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ExpenseReportType _selectedType = ExpenseReportType.category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = ref.watch(selectedMonthProvider);
    final report = ref.watch(expenseBreakdownProvider(month));
    final categories = ref.watch(categoryIndexProvider);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          ScreenHeader(
            eyebrow: AppConfig.appName,
            title: l10n.reportsTitle,
            actions: const [MonthSwitcher()],
          ),
          ChoiceSwitch<ExpenseReportType>(
            options: [
              ChoiceOption(
                value: ExpenseReportType.category,
                icon: Icons.category_outlined,
                label: l10n.reportsByCategory,
              ),
              ChoiceOption(
                value: ExpenseReportType.merchant,
                icon: Icons.storefront_outlined,
                label: l10n.reportsByMerchant,
              ),
            ],
            selected: _selectedType,
            onChanged: (type) => setState(() => _selectedType = type),
          ),
          const SizedBox(height: 12),
          report.when(
            loading: () => const Card(
              child: SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (error, _) => Card(child: FailureView(error: error)),
            data: (breakdown) => breakdown.isEmpty
                ? SizedBox(
                    height: 220,
                    child: EmptyState(
                      icon: Icons.pie_chart_outline,
                      message: l10n.reportsNoExpenses,
                    ),
                  )
                : ExpenseReportList(
                    report: breakdown,
                    categories: categories,
                    type: _selectedType,
                  ),
          ),
        ],
      ),
    );
  }
}
