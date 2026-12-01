import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/budget/domain/values/budget_progress.dart';

void main() {
  Money amount(int minorUnits) => Money(minorUnits, Currency.only);

  group('BudgetProgress.status', () {
    test('a zero limit with no spending is healthy', () {
      const progress = BudgetProgress(
        spent: Money(0, Currency.only),
        limit: Money(0, Currency.only),
      );
      expect(progress.status, BudgetStatus.healthy);
    });

    test('spending against a zero limit is exceeded', () {
      final progress = BudgetProgress(
        spent: amount(1),
        limit: amount(0),
      );
      expect(progress.status, BudgetStatus.exceeded);
    });

    test('normal limits still use the 80 percent warning', () {
      expect(
        BudgetProgress(spent: amount(8000), limit: amount(10000)).status,
        BudgetStatus.warning,
      );
      expect(
        BudgetProgress(spent: amount(7900), limit: amount(10000)).status,
        BudgetStatus.healthy,
      );
    });
  });
}
