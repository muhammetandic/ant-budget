import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:ant_budget/features/transactions/domain/values/monthly_totals.dart';

/// Streams the aggregated totals of a month. All amounts are in TRY.
final class WatchMonthlyTotalsUseCase {
  const WatchMonthlyTotalsUseCase(this._repository);

  final TransactionRepository _repository;

  Stream<MonthlyTotals> call(YearMonth period) =>
      _repository.watchMonthlyTotals(period);
}