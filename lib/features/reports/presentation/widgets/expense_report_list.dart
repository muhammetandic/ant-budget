import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/category_label.dart';
import 'package:ant_budget/features/reports/domain/values/expense_breakdown.dart';
import 'package:ant_budget/features/reports/presentation/widgets/breakdown_slice_tile.dart';
import 'package:ant_budget/features/reports/presentation/widgets/category_breakdown_chart.dart';
import 'package:ant_budget/features/reports/presentation/widgets/merchant_breakdown_list.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// One selected report dimension for a month, with its chart and details.
///
/// This widget only arranges what the domain decided; it performs no
/// aggregation of its own.
class ExpenseReportList extends StatelessWidget {
  const ExpenseReportList({
    super.key,
    required this.report,
    required this.categories,
    required this.type,
  });

  final ExpenseBreakdown report;

  /// Categories by id, for labels and colours.
  final Map<int, Category> categories;

  final ExpenseReportType type;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final l10n = context.l10n;
    final unknown = l10n.reportsUnknownCategory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (type == ExpenseReportType.category) ...[
          PanelCard(
            title: l10n.reportsByCategory,
            subtitle: l10n.dashboardByCategoryThisMonth,
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
            child: CategoryBreakdownChart(
              slices: report.byCategory,
              categories: categories,
              total: report.total,
            ),
          ),
          const SizedBox(height: 12),
          PanelCard(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Column(
              children: [
                for (
                  var index = 0;
                  index < report.byCategory.length;
                  index++
                ) ...[
                  BreakdownSliceTile(
                    label:
                        categories[report.byCategory[index].categoryId] == null
                        ? unknown
                        : categoryLabel(
                            l10n,
                            categories[report.byCategory[index].categoryId]!,
                          ),
                    slice: report.byCategory[index],
                    color:
                        categories[report.byCategory[index].categoryId] == null
                        ? palette.line
                        : Color(
                            categories[report.byCategory[index].categoryId]!
                                .colorValue,
                          ),
                  ),
                  if (index < report.byCategory.length - 1)
                    Divider(height: 1, color: palette.line),
                ],
              ],
            ),
          ),
        ] else ...[
          PanelCard(
            title: l10n.reportsByMerchant,
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
            child: MerchantBreakdownList(slices: report.byMerchant),
          ),
        ],
      ],
    );
  }
}

enum ExpenseReportType { category, merchant }
