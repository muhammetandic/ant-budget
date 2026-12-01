import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/domain/values/monthly_totals.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The history screen nests its list inside a scrolling body. Without
/// shrinkWrap the inner viewport asks for unbounded height and renders nothing.
void main() {
  testWidgets('shows stored transactions inside the scrolling screen', (
    tester,
  ) async {
    final month = YearMonth.current();
    final currency = Currency.turkishLira;
    final transaction = Transaction(
      id: 1,
      amount: Money(12050, currency),
      categoryId: 1,
      occurredAt: DateTime(month.year, month.month, 12),
      kind: TransactionKind.expense,
      description: 'Kahve',
    );
    final totals = MonthlyTotals(
      period: month,
      currency: currency,
      expenses: transaction.amount,
      income: Money.zero(currency),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          monthlyTransactionsProvider(month)
              .overrideWith((ref) => Stream.value(<Transaction>[transaction])),
          monthlyTotalsProvider(month)
              .overrideWith((ref) => Stream.value(totals)),
          categoryIndexProvider.overrideWith((ref) => const {}),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TransactionsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kahve'), findsOneWidget);
    expect(find.textContaining('Hareketleri'), findsNothing);
    expect(tester.takeException(), isNull);

    // The history screen uses the same add menu as the overview.
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Fiş tara'), findsOneWidget);
    expect(find.text('İşlem ekle'), findsOneWidget);
  });
}
