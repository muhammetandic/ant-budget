import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/year_month.dart';
import 'package:ant_budget/core/widgets/empty_state.dart';
import 'package:ant_budget/core/widgets/failure_view.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Reactive list of the transactions of [period].
///
/// Reused by the overview (compact, [limit]ed) and by the dedicated screen
/// (full height, grouped by day, swipe to delete).
class TransactionList extends ConsumerWidget {
  const TransactionList({
    super.key,
    required this.period,
    this.shrinkWrap = false,
    this.limit,
    this.emptyMessage,
    this.groupByDay = false,
    this.enableSwipeToDelete = false,
  });

  final YearMonth period;
  final bool shrinkWrap;
  final int? limit;
  final String? emptyMessage;
  final bool groupByDay;
  final bool enableSwipeToDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(monthlyTransactionsProvider(period));
    final categoriesById = ref.watch(categoryIndexProvider);

    return transactions.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => FailureView(error: error),
      data: (items) {
        final visible = limit == null
            ? items
            : items.take(limit!).toList(growable: false);
        if (visible.isEmpty) {
          return EmptyState(
            icon: Icons.receipt_long_outlined,
            message: emptyMessage ?? context.l10n.transactionsEmpty,
          );
        }

        if (groupByDay) {
          final rows = _dayRows(context, visible);
          return ListView.builder(
            shrinkWrap: shrinkWrap,
            physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
            padding: shrinkWrap
                ? EdgeInsets.zero
                : const EdgeInsets.only(bottom: 88),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              if (row is _DayHeaderData) return _DayHeader(data: row);
              final transaction = row as Transaction;
              return _tile(
                context,
                ref,
                transaction,
                categoriesById[transaction.categoryId],
              );
            },
          );
        }

        return ListView.separated(
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          padding: shrinkWrap
              ? EdgeInsets.zero
              : const EdgeInsets.only(bottom: 88),
          itemCount: visible.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, index) {
            final transaction = visible[index];
            return _tile(
              context,
              ref,
              transaction,
              categoriesById[transaction.categoryId],
            );
          },
        );
      },
    );
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    Transaction transaction,
    Category? category,
  ) {
    final tile = TransactionTile(
      transaction: transaction,
      category: category,
      onTap: () => _openEditor(context, transaction),
    );
    final id = transaction.id;
    if (!enableSwipeToDelete || id == null) return tile;

    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      background: const _DeleteBackground(),
      confirmDismiss: (_) => _confirmAndDelete(context, ref, transaction),
      child: tile,
    );
  }

  List<Object> _dayRows(BuildContext context, List<Transaction> items) {
    final l10n = context.l10n;
    final language = l10n.localeName;
    final groups = <DateTime, List<Transaction>>{};
    for (final transaction in items) {
      final date = transaction.occurredAt;
      final day = DateTime(date.year, date.month, date.day);
      (groups[day] ??= <Transaction>[]).add(transaction);
    }

    final rows = <Object>[];
    for (final entry in groups.entries) {
      var total = Money.zero(entry.value.first.amount.currency);
      for (final transaction in entry.value) {
        total = transaction.kind.isExpense
            ? total - transaction.amount
            : total + transaction.amount;
      }
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      final yesterdayDate = todayDate.subtract(const Duration(days: 1));
      final shortDate = DateFormatter.short(entry.key, languageCode: language);
      final prefix = switch (entry.key) {
        _ when entry.key == todayDate => l10n.dateToday,
        _ when entry.key == yesterdayDate => l10n.dateYesterday,
        _ => null,
      };
      final amount = MoneyFormatter.format(total, languageCode: language);
      final upperDate = _upperCase(shortDate, language);
      rows.add(
        _DayHeaderData(
          label: prefix == null
              ? upperDate
              : '${_upperCase(prefix, language)} · $upperDate',
          total: total.isNegative || total.isZero ? amount : '+$amount',
        ),
      );
      rows.addAll(entry.value);
    }
    return rows;
  }

  /// Opens the edit form of [transaction], pushed above whatever tab shows it.
  void _openEditor(BuildContext context, Transaction transaction) =>
      context.push(AppRoutes.editTransaction, extra: transaction);

  /// Asks before deleting; the swipe only completes once the user confirmed.
  Future<bool> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    Transaction transaction,
  ) async {
    final l10n = context.l10n;
    final title = transaction.displayTitle;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.transactionDeleteTitle),
        content: Text(
          l10n.transactionDeleteConfirm(
            title.isEmpty ? l10n.transactionUntitled : title,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return false;

    final id = transaction.id;
    if (id == null) return false;
    final result = await ref.read(deleteTransactionUseCaseProvider)(id);
    if (!context.mounted) return result.isOk;
    final messenger = ScaffoldMessenger.of(context);
    return result.fold(
      (failure) {
        messenger.showSnackBar(
          SnackBar(content: Text(failureMessageOf(context, failure))),
        );
        return false;
      },
      (_) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.transactionDeleted)),
        );
        return true;
      },
    );
  }
}

class _DayHeaderData {
  const _DayHeaderData({required this.label, required this.total});

  final String label;
  final String total;
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.data});

  final _DayHeaderData data;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              data.label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: palette.muted, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            data.total,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      color: scheme.errorContainer,
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }
}

String _upperCase(String value, String languageCode) {
  if (languageCode == 'tr') return value.replaceAll('i', 'İ').toUpperCase();
  return value.toUpperCase();
}
