import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/failure_mapper.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/features/categories/data/datasources/category_dao.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';
import 'package:ant_budget/features/debts/data/datasources/debt_dao.dart';
import 'package:ant_budget/features/debts/data/repositories/debt_repository_impl.dart';
import 'package:ant_budget/features/transactions/data/datasources/transaction_dao.dart';
import 'package:ant_budget/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() async => database.close());

  test('driver exceptions map to storage failures at the data boundary', () {
    // Constructing the database registers the infrastructure resolvers.
    expect(
      FailureMapper.map(
        SqliteException(message: 'boom', extendedResultCode: 1),
      ),
      isA<StorageFailure>(),
    );
  });

  test('transaction update and delete report a missing row', () async {
    final repository = TransactionRepositoryImpl(TransactionDao(database));
    final transaction = Transaction(
      id: 999,
      amount: const Money(1000, Currency.turkishLira),
      categoryId: 1,
      occurredAt: DateTime(2026, 10, 14),
      kind: TransactionKind.expense,
    );

    expect(
      (await repository.update(transaction)).failureOrNull,
      isA<NotFoundFailure>(),
    );
    expect(
      (await repository.deleteById(999)).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test('debt delete reports a missing row', () async {
    final repository = DebtRepositoryImpl(DebtDao(database));

    final result = await repository.deleteById(999);

    expect(result.failureOrNull, isA<NotFoundFailure>());
    expect(
      (await repository.toggleSettled(999, true)).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test(
    'category deletion distinguishes a missing row from one in use',
    () async {
      final dao = CategoryDao(database);

      expect(await dao.deleteIfUnused(999), DeleteCategoryOutcome.missing);
    },
  );

  test('category update reports a missing row', () async {
    final dao = CategoryDao(database);

    final result = await Result.attemptAsync(
      () => dao.save(const CategoriesCompanion(name: Value('Ghost')), id: 999),
    );

    expect(result.failureOrNull, isA<NotFoundFailure>());
  });
}
