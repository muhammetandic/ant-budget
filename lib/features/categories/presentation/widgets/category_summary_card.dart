import 'package:flutter/material.dart';
import 'package:ant_budget/core/theme/app_palette.dart';

/// Three-card strip with real category counts by direction.
class CategorySummaryCard extends StatelessWidget {
  const CategorySummaryCard({
    super.key,
    required this.totalLabel,
    required this.expenseLabel,
    required this.incomeLabel,
    required this.total,
    required this.expenses,
    required this.income,
  });

  final String totalLabel;
  final String expenseLabel;
  final String incomeLabel;
  final int total;
  final int expenses;
  final int income;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    return Card(
      child: Row(
        children: [
          _Item(
            label: totalLabel,
            value: total,
            icon: Icons.category_outlined,
            color: palette.accent,
          ),
          _divider(palette),
          _Item(
            label: expenseLabel,
            value: expenses,
            icon: Icons.trending_up,
            color: palette.negative,
          ),
          _divider(palette),
          _Item(
            label: incomeLabel,
            value: income,
            icon: Icons.trending_down,
            color: palette.positive,
          ),
        ],
      ),
    );
  }

  Widget _divider(AppPalette palette) => Container(
    width: 1,
    height: 56,
    color: palette.line,
  );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: palette.raised,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 17, color: color),
                ),
                const SizedBox(width: 6),
                Text(
                  '$value',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
