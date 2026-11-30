import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/unit.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/budget/domain/repositories/budget_repository.dart';
import 'package:ant_budget/features/budget/domain/usecases/budget_limit_rules.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';

/// Creates or replaces one category's budget for one month.
///
/// Limits must be valid and belong to an existing expense category.
final class SetCategoryBudgetUseCase {
  const SetCategoryBudgetUseCase(this._repository, this._categories);

  final BudgetRepository _repository;
  final CategoryRepository _categories;

  Future<Result<Unit, Failure>> call({
    required YearMonth period,
    required int categoryId,
    required Money limit,
  }) async {
    final rejection = BudgetLimitRules.rejectionFor(limit);
    if (rejection != null) return Result.failure(rejection);

    final categoryResult = await _categories.getById(categoryId);
    return switch (categoryResult) {
      Err<Category, Failure>(:final failure) => Result.failure(failure),
      Ok<Category, Failure>(:final value) =>
        value.kind != TransactionKind.expense
            ? const Err<Unit, Failure>(
                ValidationFailure(
                  message: 'Only expense categories can have budgets.',
                  issue: ValidationIssue.budgetCategoryMustBeExpense,
                  field: 'categoryId',
                ),
              )
            : await _repository.setCategoryLimit(
                period: period,
                categoryId: categoryId,
                limit: limit,
              ),
    };
  }
}
