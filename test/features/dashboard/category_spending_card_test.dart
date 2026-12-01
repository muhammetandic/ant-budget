import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/theme/app_theme.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/budget/domain/values/budget_progress.dart';
import 'package:ant_budget/features/budget/domain/values/category_budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/budget/presentation/widgets/category_budget_tile.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/category_spending_card.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The overview now labels the panel "Harcamalarım" and reuses the compact
/// budget row instead of its own duplicated amount line.
void main() {
  testWidgets('uses the budget row layout under the new title', (tester) async {
    final month = const YearMonth(2026, 11);
    final currency = Currency.turkishLira;
    final category = Category(
      id: 1,
      name: 'Groceries',
      icon: CategoryIcon.groceries,
      colorValue: 0xFF4CAF50,
      isDefault: true,
    );
    final summary = CategoryBudgetSummary(
      period: month,
      categoryId: 1,
      progress: BudgetProgress(
        spent: Money(12050, currency),
        limit: Money(32000, currency),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryBudgetsProvider(month).overrideWith(
            (ref) => Stream.value(<CategoryBudgetSummary>[summary]),
          ),
          categoryIndexProvider.overrideWith(
            (ref) => <int, Category>{1: category},
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: CategorySpendingCard(period: YearMonth(2026, 11)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Harcamalarım'), findsOneWidget);
    expect(find.text('Harcamaların'), findsNothing);
    expect(find.byType(CategoryBudgetTile), findsOneWidget);
    expect(find.text('₺120,50 / ₺320,00'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CategoryBudgetTile),
        matching: find.byType(LinearProgressIndicator),
      ),
      findsOneWidget,
    );
  });
}
