import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/unit.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/budget/domain/entities/category_budget.dart';

/// Port describing how the domain reads and writes category budgets.
abstract interface class BudgetRepository {
  /// Emits every category budget of [period], ordered by category id.
  Stream<List<CategoryBudget>> watchCategoryBudgets(YearMonth period);

  /// Creates or replaces [categoryId]'s limit for [period].
  Future<Result<Unit, Failure>> setCategoryLimit({
    required YearMonth period,
    required int categoryId,
    required Money limit,
  });

  /// Removes [categoryId]'s limit for [period].
  Future<Result<Unit, Failure>> deleteCategoryLimit({
    required YearMonth period,
    required int categoryId,
  });
}
