import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/presentation/choice_switch.dart';
import 'package:ant_budget/core/presentation/secondary_app_bar.dart';
import 'package:ant_budget/core/widgets/empty_state.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/debts/presentation/providers/debt_providers.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_form_sheet.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_list_tile.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_summary_card.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Screen listing debts and claims, grouped/filtered by type with summaries.
class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final debtsAsync = ref.watch(debtsListProvider);
    final activeFilter = ref.watch(activeDebtFilterProvider);
    final filtered = ref.watch(filteredDebtsProvider);

    return Scaffold(
      appBar: SecondaryAppBar(
        title: l10n.debtsTitle,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.dashboard);
          }
        },
      ),
      body: debtsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => FailureView(
          error: error,
          onRetry: () => ref.invalidate(debtsListProvider),
        ),
        data: (_) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
          children: [
            const DebtSummaryCard(),
            const SizedBox(height: 12),
            ChoiceSwitch<DebtFilter>(
              options: [
                ChoiceOption(
                  value: DebtFilter.all,
                  icon: Icons.list_alt_outlined,
                  label: l10n.debtsAll,
                ),
                ChoiceOption(
                  value: DebtFilter.claims,
                  icon: Icons.call_received,
                  label: l10n.debtsClaims,
                ),
                ChoiceOption(
                  value: DebtFilter.debts,
                  icon: Icons.call_made,
                  label: l10n.debtsDebts,
                ),
              ],
              selected: activeFilter,
              onChanged: (filter) =>
                  ref.read(activeDebtFilterProvider.notifier).select(filter),
            ),
            const SizedBox(height: 20),
            if (filtered.isEmpty)
              SizedBox(
                height: 220,
                child: EmptyState(
                  icon: Icons.handshake_outlined,
                  message: l10n.debtsEmpty,
                ),
              )
            else
              for (final entry in filtered) ...[
                DebtListTile(key: ValueKey(entry.id), entry: entry),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => DebtFormSheet.show(context),
        tooltip: l10n.debtsAddTooltip,
        icon: const Icon(Icons.add),
        label: Text(l10n.actionAdd),
      ),
    );
  }
}
