import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/theme/app_theme.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/budget/domain/values/budget_summary.dart';
import 'package:ant_budget/features/budget/presentation/providers/budget_providers.dart';
import 'package:ant_budget/features/budget/presentation/widgets/budget_progress_card.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The lime overview uses real amounts. Long Turkish currency strings must fit
/// a 360 px phone without squeezing the card into a render overflow.
void main() {
  testWidgets('budget overview fits a phone-width card', (tester) async {
    final period = const YearMonth(2026, 11);
    final currency = AppConfig.reportingCurrency;
    final summary = BudgetSummary(
      period: period,
      spent: Money(2048050, currency),
      income: Money(4280000, currency),
      limit: Money(3200000, currency),
    );

    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          budgetSummaryProvider(period)
              .overrideWith((ref) => Stream.value(summary)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328,
                child: BudgetProgressCard(period: period),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Aylık bütçe'), findsOneWidget);
    expect(find.textContaining('₺32.000'), findsOneWidget);
  });
}
