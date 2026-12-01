import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/features/settings/data/services/google_drive_backup_service.dart';

void main() {
  test('escapes drive query values', () {
    expect(GoogleDriveBackupService.escapeDriveQuery("id's"), r"id\'s");
    expect(GoogleDriveBackupService.escapeDriveQuery(r'a\b'), r'a\\b');
  });

  test('reduces remote names to safe local names', () {
    expect(
      GoogleDriveBackupService.safeBackupFileName(
        '../../ant_budget_backup_20261129_120000.sqlite',
      ),
      'ant_budget_backup_20261129_120000.sqlite',
    );
    expect(GoogleDriveBackupService.safeBackupFileName('..'), isNot('..'));
  });

  test('restored database must reach the current schema', () async {
    final directory = await Directory.systemTemp.createTemp('ant_backup_val_');
    addTearDown(() async {
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    final file = File('${directory.path}${Platform.pathSeparator}db.sqlite');
    final database = sqlite3.open(file.path);
    for (final table in const [
      'budgets',
      'category_budgets',
      'categories',
      'transactions',
      'debts',
    ]) {
      database.execute('CREATE TABLE $table (id INTEGER PRIMARY KEY)');
    }
    database.execute('PRAGMA user_version = 3');
    database.close();

    await expectLater(
      GoogleDriveBackupService.validateDatabase(
        file,
        requireCurrentSchema: true,
      ),
      throwsA(isA<FormatException>()),
    );
    await GoogleDriveBackupService.validateDatabase(file);

    final upgraded = sqlite3.open(file.path);
    upgraded.execute('ALTER TABLE categories ADD COLUMN kind TEXT');
    upgraded.execute(
      'PRAGMA user_version = ${AppDatabase.categoryKindSchemaVersion}',
    );
    upgraded.close();

    await expectLater(
      GoogleDriveBackupService.validateDatabase(
        file,
        requireCurrentSchema: true,
      ),
      throwsA(isA<FormatException>()),
    );

    final migrated = sqlite3.open(file.path);
    migrated.execute(
      'PRAGMA user_version = ${AppDatabase.currentSchemaVersion}',
    );
    migrated.close();

    await GoogleDriveBackupService.validateDatabase(
      file,
      requireCurrentSchema: true,
    );
  });
}
