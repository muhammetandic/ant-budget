import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/not_found_failure_helper.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/values/unit.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/transactions/data/datasources/transaction_dao.dart';
import 'package:ant_budget/features/receipt_scan/data/services/receipt_image_store.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/receipt_image_store.dart';
import 'package:ant_budget/features/transactions/data/mappers/transaction_mapper.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:ant_budget/features/transactions/domain/values/monthly_totals.dart';
import 'package:ant_budget/features/transactions/domain/values/transaction_filter.dart';
import 'package:ant_budget/core/utils/stream_extensions.dart';

/// Drift backed implementation of [TransactionRepository].
///
/// Its only job is orchestration: delegate to the DAO, map rows to entities and
/// turn thrown driver errors into [Failure]s. No business rule lives here.
final class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._dao, {ReceiptImageStore? images})
    : _images = images ?? DeviceReceiptImageStore();

  final TransactionDao _dao;
  final ReceiptImageStore _images;

  @override
  Stream<List<Transaction>> watch(TransactionFilter filter) => _dao
      .watch(filter)
      .map(
        (rows) => rows.map(TransactionMapper.toDomain).toList(growable: false),
      );

  @override
  Stream<MonthlyTotals> watchMonthlyTotals(YearMonth period) {
    final expenses = _dao.watchTotal(
      period: period,
      kind: TransactionKind.expense,
    );
    final income = _dao.watchTotal(
      period: period,
      kind: TransactionKind.income,
    );

    return expenses.combineLatest(
      income,
      (expenseTotal, incomeTotal) => MonthlyTotals(
        period: period,
        expenses: expenseTotal,
        income: incomeTotal,
      ),
    );
  }

  @override
  Stream<Map<int, Money>> watchExpenseTotalsByCategory(YearMonth period) =>
      _dao.watchTotalsByCategory(
        period: period,
        kind: TransactionKind.expense,
      );

  @override
  Future<Result<int, Failure>> save(Transaction transaction) =>
      Result.attemptAsync(
        () => _dao.insert(TransactionMapper.toCompanion(transaction)),
      );

  @override
  Future<Result<int, Failure>> update(Transaction transaction) {
    final id = transaction.id;
    if (id == null) {
      return Future.value(
        Result.failure(
          NotFoundFailure(
            message: 'That transaction has no stored row.',
            entityType: 'Transaction',
          ),
        ),
      );
    }
    return Result.attemptAsync(() async {
      final rows = await _dao.updateById(
        id,
        TransactionMapper.toUpdateCompanion(transaction),
      );
      if (rows == 0) {
        throw NotFoundFailureHelper.forEntity(
          entityType: 'Transaction',
          entityId: id,
        );
      }
      return id;
    });
  }

  @override
  Future<Result<Unit, Failure>> deleteById(int id) =>
      Result.attemptAsync(() async {
        final imagePath = await _dao.receiptImagePathById(id);
        final rows = await _dao.deleteById(id);
        if (rows == 0) {
          throw NotFoundFailureHelper.forEntity(
            entityType: 'Transaction',
            entityId: id,
          );
        }
        await _images.delete(imagePath);
        return Unit.instance;
      });
}
