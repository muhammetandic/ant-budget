import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/values/debt_type.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/debts/domain/entities/debt_entry.dart';

/// Aggregated totals for debts and claims.
@immutable
class DebtSummary extends Equatable {
  const DebtSummary({
    required this.totalClaims,
    required this.totalDebts,
    required this.netBalance,
    this.foreignCurrencyCount = 0,
  });

  factory DebtSummary.empty() {
    final zero = Money.zero(AppConfig.reportingCurrency);
    return DebtSummary(totalClaims: zero, totalDebts: zero, netBalance: zero);
  }

  factory DebtSummary.fromEntries(List<DebtEntry> entries) {
    final currency = AppConfig.reportingCurrency;
    var claims = Money.zero(currency);
    var debts = Money.zero(currency);
    var foreignCurrencyCount = 0;

    for (final entry in entries) {
      if (entry.isSettled) continue;
      // No exchange rate exists. Never label foreign minor units as this currency.
      // Track excluded foreign-currency entries so the UI can warn the user.
      if (entry.amount.currency != currency) {
        foreignCurrencyCount++;
        continue;
      }
      if (entry.type == DebtType.claim) {
        claims = claims + entry.amount;
      } else {
        debts = debts + entry.amount;
      }
    }

    return DebtSummary(
      totalClaims: claims,
      totalDebts: debts,
      netBalance: claims - debts,
      foreignCurrencyCount: foreignCurrencyCount,
    );
  }

  final Money totalClaims;
  final Money totalDebts;
  final Money netBalance;

  /// Number of unsettled entries excluded because their currency differs from
  /// the reporting currency. >0 means the summary is incomplete.
  final int foreignCurrencyCount;

  /// Whether the summary excludes any foreign-currency entries.
  bool get hasForeignCurrencyExclusions => foreignCurrencyCount > 0;

  @override
  List<Object?> get props =>
      [totalClaims, totalDebts, netBalance, foreignCurrencyCount];
}
