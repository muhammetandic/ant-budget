import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/presentation/category_label.dart';
import 'package:ant_budget/features/categories/presentation/providers/category_providers.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_avatar.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_form_sheet.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Compact category row: tap to edit, trailing button to delete.
///
/// Deletion is offered only while nothing is filed under the category; the rule
/// itself still lives in `DeleteCategoryUseCase`.
class CategoryListTile extends ConsumerWidget {
  const CategoryListTile({
    super.key,
    required this.category,
    required this.usageCount,
  });

  final Category category;
  final int usageCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final canDelete = usageCount == 0;
    final isIncome = category.kind == TransactionKind.income;
    final kindColor = isIncome ? palette.positive : palette.negative;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isIncome ? palette.raised : null,
          borderRadius: BorderRadius.circular(20),
          border: Border(left: BorderSide(color: kindColor, width: 3)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => CategoryFormSheet.show(context, category: category),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
              child: Row(
                children: [
                  CategoryAvatar(category: category, radius: 17),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      categoryLabel(l10n, category),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: canDelete
                        ? () => _confirmDelete(context, ref)
                        : null,
                    tooltip: canDelete
                        ? l10n.actionDelete
                        : l10n.errorCategoryInUse,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: kindColor,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: palette.raised,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.categoryDeleteTitle),
        content: Text(
          l10n.categoryDeleteConfirm(categoryLabel(l10n, category)),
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
    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(deleteCategoryUseCaseProvider)(category.id!);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    result.fold(
      (failure) => messenger.showSnackBar(
        SnackBar(content: Text(failureMessageOf(context, failure))),
      ),
      (_) => messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.categoryDeleted)),
      ),
    );
  }
}
