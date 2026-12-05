/// Schema version constants for the database migrations.
///
/// This class centralizes all schema version definitions to make migrations
/// easier to manage. When adding a new migration:
/// 1. Add a new constant with an incremented version number
/// 2. Update `latestVersion` to the new constant
/// 3. Add migration logic in `AppDatabase.migration.onUpgrade`
class SchemaHelper {
  SchemaHelper._();

  /// Initial schema version (v1) - baseline with all core tables.
  static const int v1 = 1;

  /// Added category budgets table.
  static const int categoryBudgets = 2;

  /// Added debts and claims tracking.
  static const int debts = 3;

  /// Added category kind (income/expense).
  static const int categoryKind = 4;

  /// Enforced single-currency (TRY only).
  static const int singleCurrency = 5;

  /// Latest schema version - always update this when adding new migrations.
  static const int latestVersion = singleCurrency;
}
