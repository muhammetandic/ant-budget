import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/data/database/schema/schema_helper.dart';

/// Integration test for schema migrations.
///
/// This test verifies that:
/// 1. Database can be created at the latest schema version
/// 2. All required tables exist
/// 3. Schema version is correctly reported
void main() {
  test('latest schema version is correctly set', () {
    expect(SchemaHelper.latestVersion, greaterThan(0));
  });

  group('Database Schema Tests', () {
    late AppDatabase database;

    tearDown(() async {
      await database.close();
    });

    test('can create database at latest schema version', () async {
      final nativeDb = NativeDatabase.memory();
      database = AppDatabase(nativeDb);

      final version = database.schemaVersion;
      expect(version, SchemaHelper.latestVersion);
    });

    test('all required tables exist at latest schema', () async {
      final nativeDb = NativeDatabase.memory();
      database = AppDatabase(nativeDb);

      // Check that all tables exist
      final tables = await database.customSelect(
        'SELECT name FROM sqlite_master WHERE type=\'table\' ORDER BY name',
      ).get();

      final tableNames = tables.map((r) => r.data['name'] as String).toList();

      expect(tableNames, contains('transactions'));
      expect(tableNames, contains('categories'));
      expect(tableNames, contains('budgets'));
      expect(tableNames, contains('category_budgets'));
      expect(tableNames, contains('debts'));
    });

    test('schema version matches current schema', () async {
      final nativeDb = NativeDatabase.memory();
      database = AppDatabase(nativeDb);

      expect(database.schemaVersion, SchemaHelper.latestVersion);
    });
  });
}
