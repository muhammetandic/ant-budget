import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';

/// Hand written [CategoryRepository] proving the category use cases need no
/// database, exactly like `_FakeTransactionRepository` does for transactions.
final class FakeCategoryRepository implements CategoryRepository {
  /// Transactions the fake reports per category id.
  final Map<int, int> usage = {};

  /// Categories handed to [save], in call order.
  final List<Category> saved = [];

  /// Ids handed to [deleteById], in call order.
  final List<int> deleted = [];

  /// Set to make [deleteIfUnused] fail instead of answering.
  Failure? countFailure;

  /// Ids the fake reports as already missing.
  final Set<int> missingIds = {};

  /// Budget counts the fake reports per category id.
  final Map<int, int> budgetCounts = {};

  int saveResult = 7;

  final Map<int, Category> categoriesById = {};

  @override
  Stream<List<Category>> watchAll() => Stream.value(const []);

  @override
  Stream<Map<int, int>> watchUsageCounts() => Stream.value(usage);

  @override
  Future<Result<Category, Failure>> getById(int id) async {
    final category = categoriesById[id];
    if (category == null) {
      return Result.failure(
        NotFoundFailure(
          message: 'That category no longer exists.',
          entityType: 'Category',
          entityId: id,
        ),
      );
    }
    return Result.success(category);
  }

  @override
  Future<Result<int, Failure>> save(Category category) async {
    saved.add(category);
    if (category.id != null) {
      categoriesById[category.id!] = category;
    }
    return Result.success(saveResult);
  }

  @override
  Future<Result<DeleteCategoryOutcome, Failure>> deleteIfUnused(int id) async {
    final failure = countFailure;
    if (failure != null) return Result.failure(failure);
    if (missingIds.contains(id)) {
      return Result.success(DeleteCategoryOutcome.missing);
    }
    if ((usage[id] ?? 0) > 0) {
      return Result.success(DeleteCategoryOutcome.inUse);
    }
    deleted.add(id);
    return Result.success(DeleteCategoryOutcome.deleted);
  }

  @override
  Future<int> countBudgets(int categoryId) async => budgetCounts[categoryId] ?? 0;
}
