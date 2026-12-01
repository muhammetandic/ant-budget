import 'package:drift/drift.dart';
import 'package:ant_budget/core/data/database/database_seeder.dart';
import 'package:ant_budget/core/data/error/infrastructure_failure_mapper.dart';
import 'package:ant_budget/core/data/database/tables/tables.dart';

// Imported so the generated `part` file (which references the enum columns of
// the tables) can see them: a `part` only inherits its parent library's scope.
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/debt_type.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/transaction_source.dart';

part 'app_database.g.dart';

/// The single Drift database of the application.
///
/// It is opened once (see `appDatabaseProvider`) and shared by every feature
/// data source. DAOs live inside their feature and only receive this instance,
/// which keeps query logic close to the feature that owns it.
@DriftDatabase(
  tables: [Budgets, CategoryBudgets, Categories, Transactions, Debts],
)
class AppDatabase extends _$AppDatabase {
  static const categoryBudgetSchemaVersion = 2;
  static const debtSchemaVersion = 3;
  static const categoryKindSchemaVersion = 4;

  /// Creates the database on top of [executor].
  ///
  /// Production code passes the result of `driftDatabase(name: ...)`, tests pass
  /// `NativeDatabase.memory()`.
  AppDatabase(super.executor, {List<DatabaseSeeder> seeders = const []})
    // ignore: prefer_initializing_formals
    : _seeders = seeders {
    registerInfrastructureFailureMappers();
  }

  final List<DatabaseSeeder> _seeders;
  Future<void>? _closeFuture;

  @override
  Future<void> close() => _closeFuture ??= super.close();

  @override
  int get schemaVersion => categoryKindSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      // v2 added per-category budgets. Devices already run v1 with real data,
      // so the migration is purely additive: one new table, nothing reindexed.
      if (from < categoryBudgetSchemaVersion) {
        await m.createTable(categoryBudgets);
      }
      // v3 added debts and claims tracking.
      if (from < debtSchemaVersion) await m.createTable(debts);
      // v4 added a category kind. Additive only: existing rows keep their data
      // and default to expenses; known income categories are classified below.
      // Older app versions simply ignore the new column.
      // NOTE: `ADD COLUMN ... NOT NULL DEFAULT` requires SQLite >= 3.35.
      // Android API 21-26 ship with SQLite 3.8-3.28. We try the modern syntax
      // first; if it fails (older SQLite), fall back to nullable + backfill.
      if (from < categoryKindSchemaVersion) {
        try {
          await customStatement(
            "ALTER TABLE categories ADD COLUMN kind TEXT NOT NULL DEFAULT 'expense'",
          );
        } catch (_) {
          // Older SQLite: add as nullable, backfill, then rely on Dart default.
          await customStatement(
            "ALTER TABLE categories ADD COLUMN kind TEXT",
          );
          await customStatement(
            "UPDATE categories SET kind = 'expense' WHERE kind IS NULL",
          );
        }
        // `name` is user-editable and localized; `icon` is a stable enum value.
        // Renamed salary categories must keep their income kind.
        await customStatement(
          "UPDATE categories SET kind = 'income' "
          "WHERE icon = 'salary'",
        );
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // SQLite ignores foreign keys unless asked to; the cascade of
      // `category_budgets.category_id` (and the guard on
      // `transactions.category_id`) only exists while this is set.
      await customStatement('PRAGMA foreign_keys = ON');
      if (!details.wasCreated) return;
      for (final seeder in _seeders) {
        await seeder.seed(this);
      }
    },
  );
}
