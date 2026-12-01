import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';

/// Why a category deletion attempt ended the way it did.
enum DeleteCategoryOutcome {
  /// The row existed, had no transactions and is gone.
  deleted,

  /// The row still has transactions and was kept.
  inUse,

  /// No row with that id exists.
  missing,
}

/// Port describing how the domain reads and writes categories.
abstract interface class CategoryRepository {
  /// Emits every category, alphabetically ordered, and re-emits on writes.
  Stream<List<Category>> watchAll();

  /// Emits how many transactions reference each category, keyed by category id,
  /// and re-emits whenever the categories or the transactions change.
  Stream<Map<int, int>> watchUsageCounts();

  /// Loads a category by [id], or fails with [NotFoundFailure] when missing.
  Future<Result<Category, Failure>> getById(int id);

  /// Inserts [category], or updates the stored one when it already carries an
  /// id, and returns the row id.
  Future<Result<int, Failure>> save(Category category);

  /// Deletes [id] only when no transaction references it, atomically.
  Future<Result<DeleteCategoryOutcome, Failure>> deleteIfUnused(int id);

  /// Returns the number of category budgets referencing [categoryId].
  Future<int> countBudgets(int categoryId);
}
