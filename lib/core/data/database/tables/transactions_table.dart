import 'package:drift/drift.dart';
import 'package:ant_budget/core/data/database/tables/categories_table.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/transaction_source.dart';

/// Drift table storing every recorded transaction.
///
/// All amounts are in TRY. The [currency] column is kept for backwards
/// compatibility with existing databases and defaults to TRY.
@DataClassName('TransactionDto')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Amount in minor units (kuruş), matching the `Money` value object.
  IntColumn get amountMinorUnits => integer()();

  /// Always TRY. Kept for migration compatibility; new rows default to TRY.
  TextColumn get currency => textEnum<Currency>()
      .withDefault(const Constant('TRY'))();

  TextColumn get kind => textEnum<TransactionKind>()();

  TextColumn get description =>
      text().withLength(min: 0, max: 160).withDefault(const Constant(''))();

  DateTimeColumn get occurredAt => dateTime()();

  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();

  TextColumn get source => textEnum<TransactionSource>()();

  /// Merchant name extracted from a scanned receipt, when applicable.
  TextColumn get receiptMerchant => text().nullable()();

  /// Path of the captured receipt image, kept for later review/audit.
  TextColumn get receiptImagePath => text().nullable()();
}
