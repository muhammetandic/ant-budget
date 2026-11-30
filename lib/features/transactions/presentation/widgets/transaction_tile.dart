import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_avatar.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// One transaction row: category avatar, description, signed amount and date.
///
/// Purely presentational; deleting is the list's responsibility.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.onTap,
  });

  final Transaction transaction;
  final Category? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = l10n.localeName;
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final isExpense = transaction.kind.isExpense;
    final kindColor = isExpense ? palette.negative : palette.positive;
    final currentCategory = category;
    final subtitle = DateFormatter.short(
      transaction.occurredAt,
      languageCode: language,
    );
    final title = transaction.displayTitle;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isExpense ? null : palette.raised,
        border: Border(left: BorderSide(color: kindColor, width: 3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          minVerticalPadding: 10,
          leading: currentCategory == null
              ? const UnknownCategoryAvatar(radius: 19)
              : CategoryAvatar(category: currentCategory, radius: 19),
          title: Text(
            title.isEmpty ? l10n.transactionUntitled : title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isExpense ? '-' : '+'}'
                '${MoneyFormatter.format(transaction.amount, languageCode: language)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: kindColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
