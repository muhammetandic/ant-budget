import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';

/// Validates a category and stores it, creating or updating as needed.
///
/// Whether a category is *allowed* to be created or edited is a business rule,
/// so it lives here rather than in the form that collects the fields.
final class SaveCategoryUseCase {
  const SaveCategoryUseCase(this._repository);

  /// Longest name the `categories` table accepts.
  static const int maxNameLength = 60;

  final CategoryRepository _repository;

  Future<Result<int, Failure>> call(Category category) {
    final name = category.name.trim();
    if (name.isEmpty) {
      return Future.value(
        Result.failure(
          const ValidationFailure(
            message: 'A category needs a name.',
            issue: ValidationIssue.categoryNameEmpty,
            field: 'name',
          ),
        ),
      );
    }
    if (name.length > maxNameLength) {
      return Future.value(
        Result.failure(
          ValidationFailure(
            message: 'The name must be $maxNameLength characters or fewer.',
            issue: ValidationIssue.categoryNameTooLong,
            field: 'name',
          ),
        ),
      );
    }

    // If updating an existing category and changing kind from expense to income,
    // reject if category budgets exist (budgets are expense-only).
    if (category.id != null) {
      return _repository.getById(category.id!).flatMapResult((existing) async {
        if (existing.kind == TransactionKind.expense &&
            category.kind == TransactionKind.income) {
          final budgetCount = await _repository.countBudgets(category.id!);
          if (budgetCount > 0) {
            return Result.failure(
              ValidationFailure(
                message:
                    'Cannot change category to income while budgets exist. '
                    'Delete the budgets first.',
                issue: ValidationIssue.categoryKindChangeBlocked,
                field: 'kind',
              ),
            );
          }
        }
        return _repository.save(
          Category(
            id: category.id,
            name: name,
            icon: category.icon,
            colorValue: category.colorValue,
            isDefault: category.isDefault,
            kind: category.kind,
          ),
        );
      });
    }

    // The domain normalises the name, so two spellings of the same input cannot
    // end up stored side by side.
    return _repository.save(
      Category(
        id: category.id,
        name: name,
        icon: category.icon,
        colorValue: category.colorValue,
        isDefault: category.isDefault,
        kind: category.kind,
      ),
    );
  }
}
