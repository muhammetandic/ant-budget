import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';

/// A v3 device has categories but no `kind` column. The v4 upgrade must keep
/// every row, default old categories to expenses and classify known income
/// categories without asking the user to recreate anything.
void main() {
  test('upgrades v3 in place without losing categories', () async {
    final database = AppDatabase(NativeDatabase.memory(setup: seedV3Database));

    final rows = await database.select(database.categories).get();
    expect(
      rows.map((row) => row.name),
      containsAll(['Groceries', 'Salary', 'Paycheck']),
    );
    final byName = {for (final row in rows) row.name: row.kind};
    expect(byName['Groceries'], TransactionKind.expense);
    expect(byName['Salary'], TransactionKind.income);
    // Renamed income categories are still recognised by their stable icon.
    expect(byName['Paycheck'], TransactionKind.income);

    // The upgraded schema accepts an explicitly typed new category.
    await database
        .into(database.categories)
        .insert(
          CategoriesCompanion.insert(
            name: 'Freelance',
            icon: CategoryIcon.salary,
            colorValue: 0xFF00796B,
            kind: const Value(TransactionKind.income),
          ),
        );
    expect(await database.select(database.categories).get(), hasLength(4));

    await database.close();
  });
}

/// Minimal v3 `categories` table; drift only alters this table during the
/// v3 → v4 step, so the other tables need not exist for this proof.
void seedV3Database(dynamic raw) {
  raw.execute('''
    CREATE TABLE "categories" (
      "id" INTEGER PRIMARY KEY AUTOINCREMENT,
      "name" TEXT NOT NULL CHECK (length("name") BETWEEN 1 AND 60),
      "icon" TEXT NOT NULL,
      "color_value" INTEGER NOT NULL,
      "is_default" INTEGER NOT NULL DEFAULT 0
    );
  ''');
  raw.execute("PRAGMA user_version = 3");
  raw.execute(
    "INSERT INTO categories (id, name, icon, color_value) VALUES "
    "(1, 'Groceries', 'groceries', 781652312), "
    "(2, 'Salary', 'salary', 4291453191), "
    "(3, 'Paycheck', 'salary', 4291453191);",
  );
}
