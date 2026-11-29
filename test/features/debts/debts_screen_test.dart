import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/providers/database_providers.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/debts/presentation/screens/debts_screen.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_form_sheet.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_list_tile.dart';
import 'package:ant_budget/l10n/l10n.dart';

void main() {
  Future<AppDatabase> pumpDebts(WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DebtsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return database;
  }

  Future<void> shutDown(WidgetTester tester, AppDatabase database) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(database.close);
  }

  testWidgets('displays empty state initially', (tester) async {
    final db = await pumpDebts(tester);

    expect(find.byIcon(Icons.handshake_outlined), findsOneWidget);
    expect(find.byType(DebtListTile), findsNothing);
    expect(find.byIcon(Icons.call_received), findsOneWidget);
    expect(find.byIcon(Icons.call_made), findsOneWidget);

    await shutDown(tester, db);
  });

  testWidgets('keeps the net amount right-aligned in the summary header', (
    tester,
  ) async {
    final db = await pumpDebts(tester);

    final netAmount = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.textAlign == TextAlign.end &&
          widget.style?.fontWeight == FontWeight.w700,
    );
    expect(netAmount, findsOneWidget);

    final card = tester.getRect(find.byType(Card).first);
    final amount = tester.getRect(netAmount);
    expect(card.right - amount.right, lessThan(24));

    await shutDown(tester, db);
  });

  testWidgets('adds a new claim and marks it settled', (tester) async {
    final db = await pumpDebts(tester);

    // Tap FAB
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(DebtFormSheet), findsOneWidget);

    // Fill Person and Amount
    final textFields = find.byType(TextField);
    await tester.enterText(textFields.at(0), 'John Doe');
    await tester.enterText(textFields.at(1), '150');
    await tester.pumpAndSettle();

    // Tap Save
    final saveButton = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.byType(DebtFormSheet), findsNothing);

    // Verify tile appears
    expect(find.byType(DebtListTile), findsOneWidget);
    expect(find.widgetWithText(DebtListTile, 'John Doe'), findsOneWidget);

    final amountLabel =
        '+${MoneyFormatter.format(
          Money(15000, AppConfig.reportingCurrency),
          languageCode: 'en',
        )}';
    final amount = find.text(amountLabel);
    expect(amount, findsOneWidget);
    final tile = tester.getRect(find.byType(DebtListTile).first);
    final amountRect = tester.getRect(amount);
    expect(tile.right - amountRect.right, lessThan(24));

    // Toggle settled
    final checkButton = find.widgetWithIcon(
      IconButton,
      Icons.radio_button_unchecked,
    );
    expect(checkButton, findsOneWidget);

    await tester.tap(checkButton);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await shutDown(tester, db);
  });
}
