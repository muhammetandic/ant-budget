import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/theme/app_theme.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/budget/domain/values/budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/monthly_overview_card.dart';
import 'package:ant_budget/features/transactions/domain/values/monthly_totals.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The compact hero keeps the bar, but labels it with real usage and amounts.
/// Without a budget it says so instead of rendering a meaningless empty bar.
void main() {
  final period = const YearMonth(2026, 11);
  final currency = AppConfig.reportingCurrency;

  Future<void> pumpHero(WidgetTester tester, BudgetSummary budget) async {
    final totals = MonthlyTotals(
      period: period,
      currency: currency,
      expenses: budget.spent,
      income: budget.income,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          budgetSummaryProvider(period)
              .overrideWith((ref) => Stream.value(budget)),
          monthlyTotalsProvider(period)
              .overrideWith((ref) => Stream.value(totals)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(child: MonthlyOverviewCard(period: period)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('labels the budget bar with usage and amounts', (tester) async {
    final budget = BudgetSummary(
      period: period,
      spent: Money(2048050, currency),
      income: Money(4280000, currency),
      limit: Money(3200000, currency),
    );
    await pumpHero(tester, budget);

    expect(find.text('Bakiye detayları'), findsNothing);
    expect(find.text('GÜNCEL'), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.text('Kalan bütçe'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('heroAmount'))).data,
      '₺11.519,50',
    );
    expect(find.textContaining('Bütçenin %64'), findsOneWidget);
    expect(find.textContaining('₺20.480,50 / ₺32.000,00'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('heroBudgetNote'))).textAlign,
      TextAlign.end,
    );

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(budget.usage, 0.0001));
  });

  testWidgets('fills the bar when spending passes the limit', (tester) async {
    final budget = BudgetSummary(
      period: period,
      spent: Money(400000, currency),
      income: Money(428000, currency),
      limit: Money(320000, currency),
    );
    await pumpHero(tester, budget);

    expect(budget.usage, greaterThan(1));
    expect(find.textContaining('Bütçenin %125'), findsOneWidget);
    expect(find.textContaining('₺4.000,00 / ₺3.200,00'), findsOneWidget);

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1.0);
  });

  testWidgets('reports a missing budget instead of an empty bar', (
    tester,
  ) async {
    await pumpHero(
      tester,
      BudgetSummary(
        period: period,
        spent: Money(2048050, currency),
        income: Money(4280000, currency),
      ),
    );

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Toplam harcama'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('heroAmount'))).data,
      '₺20.480,50',
    );
    expect(find.text('Bu ay için bütçe belirlenmedi.'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('heroBudgetNote'))).textAlign,
      TextAlign.end,
    );
  });
}
