import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/app/app_composition.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/providers/database_providers.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/transaction_source.dart';
import 'package:ant_budget/features/categories/data/datasources/default_category_seeder.dart';
import 'package:ant_budget/features/receipt_scan/domain/entities/scanned_receipt.dart';
import 'package:ant_budget/features/receipt_scan/presentation/widgets/receipt_review_form.dart';
import 'package:ant_budget/features/transactions/data/mappers/transaction_mapper.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// What the user actually sees: the review form opens with the category of the
/// scanned shop already selected.
void main() {
  /// Pumps the review form for a receipt from [merchantName] against an
  /// in-memory database, optionally already holding [past] transactions.
  /// Closes the tree inside the test so Riverpod cancels its drift streams
  /// before the fake clock stops (see `widget_test.dart`).
  Future<void> shutDown(WidgetTester tester, AppDatabase database) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(database.close);
  }

  Future<AppDatabase> pumpForm(
    WidgetTester tester,
    String? merchantName, {
    List<Transaction> past = const [],
    Money total = const Money(29390, Currency.only),
  }) async {
    final database = AppDatabase(
      NativeDatabase.memory(),
      seeders: const [DefaultCategorySeeder()],
    );
    addTearDown(() => shutDown(tester, database));
    for (final transaction in past) {
      await database
          .into(database.transactions)
          .insert(TransactionMapper.toCompanion(transaction));
    }

    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('Dashboard')),
      ),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appProviderOverrides,
          appDatabaseProvider.overrideWithValue(database),
        ],
        child: MaterialApp.router(
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => Scaffold(body: child!),
        ),
      ),
    );
    // Navigate to the review form route.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appProviderOverrides,
          appDatabaseProvider.overrideWithValue(database),
        ],
        child: MaterialApp.router(
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => Scaffold(
            body: ReceiptReviewForm(
              receipt: ScannedReceipt(
                total: total,
                purchasedAt: DateTime(2026, 10, 16),
                merchantName: merchantName,
              ),
              imagePath: '/no/such/receipt.jpg',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return database;
  }

  /// The database id the category dropdown is currently showing.
  int? selectedCategory(WidgetTester tester) => tester
      .state<FormFieldState<int>>(find.byType(DropdownButtonFormField<int>))
      .value;

  Transaction filed(String merchant, int categoryId) => Transaction(
    amount: const Money(1000, Currency.only),
    categoryId: categoryId,
    occurredAt: DateTime(2026, 10, 14),
    kind: TransactionKind.expense,
    source: TransactionSource.receiptScan,
    receiptMerchant: merchant,
  );

  testWidgets('preselects the category of the scanned shop', (tester) async {
    await pumpForm(tester, 'ŞOK');

    // ŞOK is a grocery shop, and the seeded "Groceries" is id 1.
    expect(selectedCategory(tester), 1);
  });

  testWidgets('preselects the category the shop was filed under', (
    tester,
  ) async {
    // "Shopping" is id 4 of the seeded categories.
    await pumpForm(tester, 'Yıldız Bakkal', past: [filed('Yıldız Bakkal', 4)]);

    expect(selectedCategory(tester), 4);
  });

  testWidgets('leaves the dropdown empty for an unknown shop', (tester) async {
    await pumpForm(tester, 'Yıldız Bakkal');

    expect(selectedCategory(tester), isNull);
  });

  testWidgets('updates the dropdown when the suggestion changes', (
    tester,
  ) async {
    final database = await pumpForm(tester, 'Yıldız Bakkal');
    expect(selectedCategory(tester), isNull);

    // A later receipt for the same shop now files it under "Shopping".
    await database
        .into(database.transactions)
        .insert(TransactionMapper.toCompanion(filed('Yıldız Bakkal', 4)));
    await tester.pumpAndSettle();

    expect(selectedCategory(tester), 4);
  });

  testWidgets('keeps a cleared category when the suggestion changes', (
    tester,
  ) async {
    final database = await pumpForm(tester, 'ŞOK');
    final dropdown = tester.state<FormFieldState<int>>(
      find.byType(DropdownButtonFormField<int>),
    );
    dropdown.didChange(null);
    await tester.pumpAndSettle();
    expect(selectedCategory(tester), isNull);

    await database
        .into(database.transactions)
        .insert(TransactionMapper.toCompanion(filed('ŞOK', 4)));
    await tester.pumpAndSettle();

    expect(selectedCategory(tester), isNull);
  });
}