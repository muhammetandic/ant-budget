import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';

/// Aggregated income and expenses of one month. All amounts are in TRY.
@immutable
final class MonthlyTotals extends Equatable {
  const MonthlyTotals({
    required this.period,
    required this.expenses,
    required this.income,
  });

  /// A month without any transaction.
  factory MonthlyTotals.empty(YearMonth period) => MonthlyTotals(
    period: period,
    expenses: Money.zero(Currency.only),
    income: Money.zero(Currency.only),
  );

  final YearMonth period;
  final Money expenses;
  final Money income;

  /// Net result of the month (`income - expenses`, can be negative).
  Money get balance => income - expenses;

  @override
  List<Object?> get props => [period, expenses, income];
}