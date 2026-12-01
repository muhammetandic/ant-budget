import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/debt_type.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/debts/domain/entities/debt_entry.dart';
import 'package:ant_budget/features/debts/domain/values/debt_summary.dart';

void main() {
  test('calculates correct totals and ignores settled items', () {
    final entries = [
      DebtEntry(
        id: 1,
        person: 'Alice',
        amount: Money(10000, Currency.only),
        type: DebtType.claim,
        dueDate: DateTime(2026, 11, 14),
      ),
      DebtEntry(
        id: 2,
        person: 'Bob',
        amount: Money(3000, Currency.only),
        type: DebtType.debt,
        dueDate: DateTime(2026, 11, 14),
      ),
      DebtEntry(
        id: 3,
        person: 'Charlie',
        amount: Money(5000, Currency.only),
        type: DebtType.claim,
        dueDate: DateTime(2026, 11, 14),
        isSettled: true,
      ),
    ];

    final summary = DebtSummary.fromEntries(entries);

    expect(summary.totalClaims, Money(10000, Currency.only));
    expect(summary.totalDebts, Money(3000, Currency.only));
    expect(summary.netBalance, Money(7000, Currency.only));
  });

  test('empty entries produce zero summary', () {
    final summary = DebtSummary.empty();

    expect(summary.totalClaims.isZero, isTrue);
    expect(summary.totalDebts.isZero, isTrue);
    expect(summary.netBalance.isZero, isTrue);
  });
}