import 'package:drift/drift.dart';
import 'package:ant_budget/core/data/database/database_seeder.dart';
import 'package:ant_budget/core/data/database/schema/schema_helper.dart';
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
/// It is opened once (see `appDatabaseProvider`) and kept alive for the whole
/// app, then closed when the provider container is disposed. Every feature DAO
/// depends on this provider, which is the dependency inversion the domain relies
/// on: nothing above the data layer ever mentions Drift.
@DriftDatabase(
  tables: [Budgets, CategoryBudgets, Categories, Transactions, Debts],
)
class AppDatabase extends _$AppDatabase {
  static const categoryBudgetSchemaVersion = SchemaHelper.categoryBudgets;
  static const debtSchemaVersion = SchemaHelper.debts;
  static const categoryKindSchemaVersion = SchemaHelper.categoryKind;
  static const currencyOnlySchemaVersion = SchemaHelper.singleCurrency;

  /// Version the running app expects after every migration has run.
  ///
  /// Keep this pointing at the newest migration. Backup validation uses it to
  /// decide whether a restored database is safe to keep.
  static const currentSchemaVersion = SchemaHelper.latestVersion;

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
  int get schemaVersion => currentSchemaVersion;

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
      // The column is nullable in SQLite to support versions < 3.35 where
      // ALTER TABLE ... NOT NULL DEFAULT is not supported. The mapper applies
      // the default (expense) when reading NULL values.
      if (from < categoryKindSchemaVersion) {
        await customStatement(
          "ALTER TABLE categories ADD COLUMN kind TEXT",
        );
        await customStatement(
          "UPDATE categories SET kind = 'expense' WHERE kind IS NULL",
        );
        // `name` is user-editable and localized; `icon` is a stable enum value.
        // Renamed salary categories must keep their income kind.
        await customStatement(
          "UPDATE categories SET kind = 'income' "
          "WHERE icon = 'salary'",
        );
      }
      // v5: Currency is now TRY-only. The currency columns on transactions,
      // budgets, category_budgets and debts get a default of TRY. Existing
      // NULL values are backfilled to TRY. Only run if tables exist (tests may
      // create partial schemas).
      if (from < currencyOnlySchemaVersion) {
        final tables = await customSelect(
          "SELECT name FROM sqlite_master WHERE type='table'",
        ).get();
        final tableNames = tables.map((r) => r.data['name'] as String).toSet();
        if (tableNames.contains('transactions')) {
          await customStatement(
            "UPDATE transactions SET currency = 'TRY' WHERE currency IS NULL",
          );
        }
        if (tableNames.contains('budgets')) {
          await customStatement(
            "UPDATE budgets SET currency = 'TRY' WHERE currency IS NULL",
          );
        }
        if (tableNames.contains('category_budgets')) {
          await customStatement(
            "UPDATE category_budgets SET currency = 'TRY' WHERE currency IS NULL",
          );
        }
        if (tableNames.contains('debts')) {
          await customStatement(
            "UPDATE debts SET currency = 'TRY' WHERE currency IS NULL",
          );
        }
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // SQLite ignores foreign keys unless asked to; the cascade of
      // `category_budgets.category_id` (and the guard on
      // `transactions.category_id`) only exists while this is set.
      await customStatement('PRAGMA foreign_keys = ON');
      // Seeders are now idempotent; run on every open to recover from partial
      // seeding failures on first launch.
      for (final seeder in _seeders) {
        await seeder.seed(this);
      }
    },
  );
}
