import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/debt_type.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/unit.dart';
import 'package:ant_budget/features/debts/data/providers/debt_data_providers.dart';
import 'package:ant_budget/features/debts/domain/entities/debt_entry.dart';
import 'package:ant_budget/features/debts/domain/repositories/debt_repository.dart';
import 'package:ant_budget/features/debts/presentation/widgets/debt_list_tile.dart';
import 'package:ant_budget/l10n/l10n.dart';

class _FailingToggleRepository implements DebtRepository {
  const _FailingToggleRepository(this.entry);

  final DebtEntry entry;

  @override
  Stream<List<DebtEntry>> watchAll() => Stream.value([entry]);

  @override
  Future<Result<int, Failure>> save(DebtEntry entry) async => Result.ok(1);

  @override
  Future<Result<Unit, Failure>> deleteById(int id) async =>
      const Result.ok(Unit.instance);

  @override
  Future<Result<Unit, Failure>> toggleSettled(int id, bool isSettled) async =>
      Result.failure(const StorageFailure(message: 'disk full'));
}

void main() {
  testWidgets('shows the failure when toggling settled status fails', (
    tester,
  ) async {
    final entry = DebtEntry(
      id: 1,
      person: 'Alice',
      amount: Money(10000, Currency.only),
      type: DebtType.claim,
      dueDate: DateTime(2026, 11, 14),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          debtRepositoryProvider.overrideWithValue(
            _FailingToggleRepository(entry),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DebtListTile(entry: entry)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.radio_button_unchecked));
    await tester.pumpAndSettle();

    expect(
      find.text('The local database could not complete the operation.'),
      findsOneWidget,
    );
  });
}
