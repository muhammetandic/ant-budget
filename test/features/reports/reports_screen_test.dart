import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/app/app_composition.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/providers/database_providers.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/categories/data/datasources/default_category_seeder.dart';
import 'package:ant_budget/features/reports/presentation/screens/reports_screen.dart';
import 'package:ant_budget/features/reports/presentation/widgets/category_breakdown_chart.dart';
import 'package:ant_budget/features/transactions/data/mappers/transaction_mapper.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// A notifier that always returns a fixed month.
class _FixedMonthNotifier extends SelectedMonth {
  _FixedMonthNotifier(this._month);

  final YearMonth _month;

  @override
  YearMonth build() => _month;

  @override
  void next() {}

  @override
  void previous() {}
}

/// What the user sees: the report of the selected month, split by category and
/// by shop, with income and other months left out of the numbers.
void main() {
  /// Boots the screen in Turkish against a freshly seeded, in-memory database.
  /// Closes the tree inside the test so Riverpod cancels its drift streams
  /// before the fake clock stops (see `widget_test.dart`).
  Future<void> shutDown(WidgetTester tester, AppDatabase database) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(database.close);
  }

  Future<AppDatabase> pumpReport(
    WidgetTester tester, {
    List<Transaction> rows = const [],
    YearMonth month = const YearMonth(2026, 10),
  }) async {
    final database = AppDatabase(
      NativeDatabase.memory(),
      seeders: const [DefaultCategorySeeder()],
    );
    addTearDown(() => shutDown(tester, database));
    for (final row in rows) {
      await database
          .into(database.transactions)
          .insert(TransactionMapper.toCompanion(row));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appProviderOverrides,
          appDatabaseProvider.overrideWithValue(database),
          // Override the selectedMonthProvider with a test notifier that returns a fixed month.
          // The generated provider's overrideWith expects a no-arg factory returning SelectedMonth.
          (selectedMonthProvider as dynamic).overrideWith(() => _FixedMonthNotifier(month)),
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReportsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return database;
  }

  Transaction expense({
    required int minorUnits,
    required int categoryId,
    DateTime? occurredAt,
    String? merchant,
    TransactionKind kind = TransactionKind.expense,
  }) => Transaction(
    amount: Money(minorUnits, Currency.turkishLira),
    categoryId: categoryId,
    occurredAt: occurredAt ?? DateTime(2026, 10, 15),
    kind: kind,
    receiptMerchant: merchant,
  );

  testWidgets('shows expenses by category and by shop for the current month', (
    tester,
  ) async {
    await pumpReport(
      tester,
      rows: [
        expense(minorUnits: 12000, categoryId: 1, merchant: 'ŞOK'),
        expense(
          minorUnits: 4000,
          categoryId: 1,
          merchant: 'sok market',
          occurredAt: DateTime(2026, 10, 14),
        ),
        // A hand written entry without a shop: counted, but not attributed.
        expense(minorUnits: 4000, categoryId: 2),
        // Income never reaches the report.
        expense(
          minorUnits: 50000,
          categoryId: 8,
          merchant: 'ACME',
          kind: TransactionKind.income,
        ),
        // Another month is another report.
        expense(
          minorUnits: 9999,
          categoryId: 1,
          merchant: 'OLD',
          occurredAt: DateTime(2000, 1, 1),
        ),
      ],
    );

    // The donut's hole is the only place the month total is printed.
    expect(find.text('₺200,00'), findsOneWidget);
    // The category segment carries the heading copy, so it appears twice:
    // once in the segmented button and once above the chart.
    expect(find.text('Kategoriye göre giderler'), findsNWidgets(2));
    expect(find.text('İşyerine göre giderler'), findsOneWidget);

    // Groceries: 12.000 + 4.000 = 16.000 of 20.000, two transactions.
    expect(find.text('Market'), findsOneWidget);
    expect(find.text('Yemek'), findsOneWidget);
    expect(find.text('2 işlem'), findsWidgets);
    expect(find.text('%80'), findsWidgets);
    expect(find.text('%20'), findsWidgets);

    // The shop report is a separate segment now.
    await tester.tap(find.text('İşyerine göre giderler'));
    await tester.pumpAndSettle();

    // Both spellings of the chain landed in one row, labelled with the one the
    // user saw most recently; the income's shop never appears.
    expect(find.text('ŞOK'), findsOneWidget);
    expect(find.text('ACME'), findsNothing);
    expect(find.text('₺500,00'), findsNothing);
    expect(find.text('₺99,99'), findsNothing);
  });

  testWidgets('reports a month without expenses as empty', (tester) async {
    await pumpReport(
      tester,
      rows: [
        expense(
          minorUnits: 50000,
          categoryId: 8,
          merchant: 'ACME',
          kind: TransactionKind.income,
        ),
      ],
    );

    expect(find.text('Bu ay için gider kaydı yok.'), findsOneWidget);
    expect(find.byType(CategoryBreakdownChart), findsNothing);
  });

  testWidgets('says so when no expense carries a shop', (tester) async {
    await pumpReport(tester, rows: [expense(minorUnits: 4000, categoryId: 2)]);

    // The shop dimension has its own segment; there is nothing to list.
    await tester.tap(find.text('İşyerine göre giderler'));
    await tester.pumpAndSettle();

    expect(find.text('İşyeri bilgisi olan gider kaydı yok.'), findsOneWidget);
  });
}
