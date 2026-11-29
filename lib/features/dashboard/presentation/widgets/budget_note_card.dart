import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/budget/domain/values/budget_progress.dart';
import 'package:ant_budget/features/budget/domain/values/category_budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/budget/presentation/widgets/budget_status_palette.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// End-of-month reminder driven by the tightest real budget of the month.
class BudgetNoteCard extends ConsumerWidget {
  const BudgetNoteCard({super.key, required this.period});

  final YearMonth period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthly = ref.watch(budgetSummaryProvider(period));
    final categoryBudgets = ref.watch(categoryBudgetsProvider(period));
    final l10n = context.l10n;
    final palette = context.designPalette;

    final Widget child;
    if (monthly.isLoading || categoryBudgets.isLoading) {
      child = const SizedBox(
        height: 24,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    } else if (monthly.hasError || categoryBudgets.hasError) {
      child = FailureView(
        error:
            monthly.error ??
            categoryBudgets.error ??
            const UnexpectedFailure(),
      );
    } else {
      BudgetProgress? tightest;
      for (final summary
          in categoryBudgets.value ?? const <CategoryBudgetSummary>[]) {
        final progress = summary.progress;
        if (progress.status == BudgetStatus.noBudget) continue;
        if (tightest == null || progress.usage > tightest.usage) {
          tightest = progress;
        }
      }
      final progress = tightest ?? monthly.value?.progress;
      child = Text(
        progress == null || progress.status == BudgetStatus.noBudget
            ? l10n.budgetNoneSet
            : BudgetStatusPalette.labelFor(context, progress),
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: palette.muted, height: 1.5),
      );
    }

    return PanelCard(
      title: l10n.dashboardNote,
      subtitle: l10n.dashboardNoteSubtitle,
      action: Icon(
        Icons.tips_and_updates_outlined,
        color: palette.accent,
        size: 20,
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: child,
    );
  }
}
