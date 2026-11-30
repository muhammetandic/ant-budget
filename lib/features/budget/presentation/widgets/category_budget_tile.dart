import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/budget/domain/values/category_budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/widgets/budget_status_palette.dart';
import 'package:ant_budget/features/budget/presentation/widgets/category_budget_sheet.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/category_label.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_avatar.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// One category's budget: name with right-aligned amounts, plus a usage bar
/// that starts after the icon and sits directly under the text.
///
/// The palette colour carries the warning state, so the row drops the percent,
/// the "limit" word and the derived remaining value.
/// [category] is nullable because a category can be deleted a moment before
/// the list rebuilds; such a row renders as "unknown" instead of crashing.
class CategoryBudgetTile extends StatelessWidget {
  const CategoryBudgetTile({
    super.key,
    required this.summary,
    required this.category,
  });

  final CategoryBudgetSummary summary;
  final Category? category;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final progress = summary.progress;
    final color = BudgetStatusPalette.colorFor(
      progress.status,
      theme.colorScheme,
    );
    final category = this.category;
    final limit = progress.limit;
    String format(Money money) =>
        MoneyFormatter.format(money, languageCode: l10n.localeName);
    final amountLine = limit == null
        ? '${format(progress.spent)} · ${l10n.budgetNoneSet}'
        : '${format(progress.spent)} / ${format(limit)}';

    return InkWell(
      onTap: () => CategoryBudgetSheet.show(
        context,
        period: summary.period,
        initial: summary,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
        child: Row(
          children: [
            category == null
                ? const UnknownCategoryAvatar(radius: 19)
                : CategoryAvatar(category: category, radius: 19),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category == null
                              ? l10n.reportsUnknownCategory
                              : categoryLabel(l10n, category),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          amountLine,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.muted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress.usage.clamp(0.0, 1.0).toDouble(),
                      minHeight: 6,
                      color: color,
                      backgroundColor: palette.line,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
