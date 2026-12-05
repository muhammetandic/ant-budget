import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/providers/database_providers.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/data/database/seeders/default_category_seeder.dart';
import 'package:ant_budget/features/transactions/data/mappers/transaction_mapper.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_list.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// What the user sees: swiping a transaction away asks first, and only a
/// confirmation actually deletes it.
void main() {
  /// Boots the list over a database holding one transaction of this month.
  /// Closes the tree inside the test so Riverpod cancels its drift streams
  /// before the fake clock stops (see `widget_test.dart`).
  Future<void> shutDown(WidgetTester tester, AppDatabase database) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(database.close);
  }

  Future<AppDatabase> pumpList(
    WidgetTester tester, {
    List<Transaction>? rows,
    bool groupByDay = false,
  }) async {
    final database = AppDatabase(
      NativeDatabase.memory(),
      seeders: const [DefaultCategorySeeder()],
    );
    addTearDown(() => shutDown(tester, database));
    for (final row
        in rows ??
        [
          Transaction(
            amount: Money(12050, Currency.turkishLira),
            categoryId: 1,
            occurredAt: DateTime.now(),
            kind: TransactionKind.expense,
            description: 'Kahve',
          ),
        ]) {
      await database
          .into(database.transactions)
          .insert(TransactionMapper.toCompanion(row));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TransactionList(
              period: YearMonth.current(),
              groupByDay: groupByDay,
              enableSwipeToDelete: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return database;
  }

  testWidgets('keeps the transaction when the deletion is cancelled', (
    tester,
  ) async {
    final database = await pumpList(tester);

    await tester.drag(find.text('Kahve'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('İşlem silinsin mi?'), findsOneWidget);
    expect(
      find.text('Kahve silinsin mi? Bu işlem geri alınamaz.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    // The row sprang back and is still there.
    expect(find.text('Kahve'), findsOneWidget);
    expect(await database.select(database.transactions).get(), hasLength(1));
  });

  testWidgets('deletes the transaction once the deletion is confirmed', (
    tester,
  ) async {
    final database = await pumpList(tester);

    await tester.drag(find.text('Kahve'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();

    expect(await database.select(database.transactions).get(), isEmpty);
    expect(find.text('İşlem silindi.'), findsOneWidget);
  });

  testWidgets('a balanced day shows no plus sign on its zero total', (
    tester,
  ) async {
    final day = DateTime.now();
    await pumpList(
      tester,
      groupByDay: true,
      rows: [
        Transaction(
          amount: Money(5000, Currency.turkishLira),
          categoryId: 1,
          occurredAt: day,
          kind: TransactionKind.expense,
          description: 'Kahve',
        ),
        Transaction(
          amount: Money(5000, Currency.turkishLira),
          categoryId: 2,
          occurredAt: day,
          kind: TransactionKind.income,
          description: 'Gelir',
        ),
      ],
    );

    expect(find.text('+₺0,00'), findsNothing);
    expect(find.text('₺0,00'), findsOneWidget);
  });

  testWidgets('day group label is not duplicated for plain dates', (
    tester,
  ) async {
    await pumpList(
      tester,
      groupByDay: true,
      rows: [
        Transaction(
          amount: Money(5000, Currency.turkishLira),
          categoryId: 1,
          occurredAt: DateTime(2026, 4, 10),
          kind: TransactionKind.expense,
          description: 'Kahve',
        ),
      ],
    );

    // Turkish April short name is "Nis" -> locale-aware upper case "NİS".
    expect(find.text('10 NİS 2026'), findsOneWidget);
    expect(find.textContaining('10 NİS 2026 · 10 NİS 2026'), findsNothing);
  });
}
