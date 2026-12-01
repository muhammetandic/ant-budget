import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/values/money.dart';

/// Validation every budget limit has to pass, whatever it is attached to.
///
/// One definition shared by the month's limit and by each category limit: both
/// are amounts the user typed. All amounts are in TRY.
abstract final class BudgetLimitRules {
  /// The failure [limit] violates, or `null` when the value may be stored.
  static Failure? rejectionFor(Money limit) {
    if (!limit.isPositive) {
      return const ValidationFailure(
        message: 'A budget must be greater than zero.',
        issue: ValidationIssue.budgetNotPositive,
        field: 'limit',
      );
    }
    return null;
  }
}