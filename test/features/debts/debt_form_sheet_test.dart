import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/providers/database_providers.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/debt_type.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/debts/data/datasources/debt_dao.dart';
import 'package:ant_budget/features/debts/data/repositories/debt_repository_impl.dart';
import 'package:ant_budget/features/debts/domain/entities/debt_entry.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_form_sheet.dart';
import 'package:ant_budget/l10n/l10n.dart';

void main() {
  /// Boots the sheet against a database that already holds the entry, so both
  /// outcomes of the confirmation can be checked against stored data.
  Future<({AppDatabase database, DebtEntry entry})> bootSheet(
    WidgetTester tester, {
    Locale? locale,
  }) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await tester.runAsync(database.close);
    });

    final template = DebtEntry(
      person: 'Alice',
      amount: Money(10000, Currency.turkishLira),
      type: DebtType.claim,
      dueDate: DateTime(2026, 11, 14),
    );
    final id = await DebtRepositoryImpl(DebtDao(database))
        .save(template)
        .then((result) => result.valueOrNull!);
    final entry = DebtEntry(
      id: id,
      person: template.person,
      amount: template.amount,
      type: template.type,
      dueDate: template.dueDate,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DebtFormSheet(entry: entry)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (database: database, entry: entry);
  }

  Future<void> openConfirmation(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
  }

  testWidgets('asks for confirmation before deleting a debt', (tester) async {
    await bootSheet(tester);
    await openConfirmation(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Delete debt or claim?'), findsOneWidget);
    expect(find.textContaining('Alice'), findsWidgets);
  });

  testWidgets('cancelling keeps the stored debt', (tester) async {
    final booted = await bootSheet(tester);
    await openConfirmation(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(DebtFormSheet), findsOneWidget);
    expect(
      await booted.database.select(booted.database.debts).get(),
      hasLength(1),
    );
  });

  testWidgets('confirming deletes the stored debt', (tester) async {
    final booted = await bootSheet(tester);
    await openConfirmation(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(await booted.database.select(booted.database.debts).get(), isEmpty);
  });

  testWidgets('prefills the amount with the active locale separators', (
    tester,
  ) async {
    await bootSheet(tester, locale: const Locale('tr'));

    final amountField = tester.widget<TextField>(
      find.byType(TextField).last,
    );
    expect(amountField.controller?.text, '100,00');
  });
}
