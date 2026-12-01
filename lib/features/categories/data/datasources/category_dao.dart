import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/failure_stream_x.dart';
import 'package:ant_budget/core/utils/stream_extensions.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';

/// Data source owning every SQL statement that touches `categories`.
///
/// The usage queries also read `transactions`, which is fine: both tables belong
/// to the core schema, so counting references here keeps the categories feature
/// from having to depend on the transactions feature.
class CategoryDao {
  CategoryDao(this._database);

  final AppDatabase _database;

  /// Streams all categories ordered by name.
  Stream<List<CategoryDto>> watchAll() => (_database.select(
    _database.categories,
  )..orderBy([(c) => OrderingTerm.asc(c.name)])).watch().mapErrorsToFailures();

  /// Streams how many transactions and budgets reference each category,
  /// keyed by category id. Categories without references are absent.
  Stream<Map<int, int>> watchUsageCounts() {
    final txTable = _database.transactions;
    final txCategoryId = txTable.categoryId;
    final txTotal = txTable.id.count();
    final txQuery = _database.selectOnly(txTable)
      ..addColumns([txCategoryId, txTotal])
      ..groupBy([txCategoryId]);

    final budgetTable = _database.categoryBudgets;
    final budgetCategoryId = budgetTable.categoryId;
    final budgetTotal = budgetTable.id.count();
    final budgetQuery = _database.selectOnly(budgetTable)
      ..addColumns([budgetCategoryId, budgetTotal])
      ..groupBy([budgetCategoryId]);

    return txQuery.watch().combineLatest(
      budgetQuery.watch(),
      (txRows, budgetRows) {
        final map = <int, int>{};
        for (final row in txRows) {
          final id = row.read(txCategoryId)!;
          map[id] = (map[id] ?? 0) + row.read(txTotal)!;
        }
        for (final row in budgetRows) {
          final id = row.read(budgetCategoryId)!;
          map[id] = (map[id] ?? 0) + row.read(budgetTotal)!;
        }
        return map;
      },
    ).mapErrorsToFailures();
  }

  /// Whether a category with [id] still exists.
  Future<bool> existsById(int id) async {
    final count = _database.categories.id.count();
    final query = _database.selectOnly(_database.categories)
      ..addColumns([count])
      ..where(_database.categories.id.equals(id));
    return (await query.getSingle()).read(count) == 1;
  }

  /// Loads a category row by [id], or throws [NotFoundFailure].
  Future<CategoryDto> getById(int id) async {
    final query = _database.select(_database.categories)
      ..where((c) => c.id.equals(id))
      ..limit(1);
    final row = await query.getSingleOrNull();
    if (row == null) {
      throw NotFoundFailure(
        message: 'That category no longer exists.',
        entityType: 'Category',
        entityId: id,
      );
    }
    return row;
  }

  /// Counts the transactions currently referencing [categoryId].
  Future<int> countTransactions(int categoryId) {
    final table = _database.transactions;
    final total = table.id.count();
    final query = _database.selectOnly(table)
      ..addColumns([total])
      ..where(table.categoryId.equals(categoryId));

    return query.map((row) => row.read(total) ?? 0).getSingle();
  }

  /// Counts the category budgets currently referencing [categoryId].
  Future<int> countBudgets(int categoryId) {
    final table = _database.categoryBudgets;
    final total = table.id.count();
    final query = _database.selectOnly(table)
      ..addColumns([total])
      ..where(table.categoryId.equals(categoryId));

    return query.map((row) => row.read(total) ?? 0).getSingle();
  }

  /// Inserts [companion], or updates the row with [id] when it is not null.
  Future<int> save(CategoriesCompanion companion, {int? id}) async {
    if (id == null) {
      return _database.into(_database.categories).insert(companion);
    }
    final rows = await (_database.update(
      _database.categories,
    )..where((c) => c.id.equals(id))).write(companion);
    if (rows == 0) {
      throw NotFoundFailure(
        message: 'That category no longer exists.',
        entityType: 'Category',
        entityId: id,
      );
    }
    return id;
  }

  /// Deletes a row by id; returns the number of deleted rows.
  Future<int> deleteById(int id) => (_database.delete(
    _database.categories,
  )..where((c) => c.id.equals(id))).go();

  /// Checks existence and usage, then deletes in one database transaction.
  ///
  /// Uses a transaction with a retry on FK constraint violation to handle the
  /// race where a concurrent write inserts a referencing row between the
  /// usage check and the delete.
  Future<DeleteCategoryOutcome> deleteIfUnused(int id) =>
      _database.transaction(() async {
        if (!await existsById(id)) return DeleteCategoryOutcome.missing;
        if (await countTransactions(id) > 0) {
          return DeleteCategoryOutcome.inUse;
        }
        if (await countBudgets(id) > 0) {
          return DeleteCategoryOutcome.inUse;
        }
        try {
          await deleteById(id);
        } on SqliteException catch (e) {
          // SQLite extended result code for foreign key constraint violation.
          if (e.extendedResultCode == 787) {
            return DeleteCategoryOutcome.inUse;
          }
          rethrow;
        }
        return DeleteCategoryOutcome.deleted;
      });
}
