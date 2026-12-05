import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/not_found_failure_helper.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:ant_budget/features/transactions/domain/usecases/transaction_rules.dart';

/// Replaces a stored transaction with the user's edited copy.
///
/// The rules are the same as when creating one ([TransactionRules]); the only
/// added requirement is that the entity already has a database identity, since
/// there is nothing to overwrite without one.
final class UpdateTransactionUseCase {
  const UpdateTransactionUseCase(this._repository, this._categories);

  final TransactionRepository _repository;
  final CategoryRepository _categories;

  Future<Result<int, Failure>> call(Transaction transaction) async {
    final id = transaction.id;
    if (id == null || id <= 0) {
      return Result.failure(
        NotFoundFailureHelper.forEntity(
          entityType: 'Transaction',
          entityId: id,
        ),
      );
    }
    final rejection = TransactionRules.rejectionFor(transaction);
    if (rejection != null) return Result.failure(rejection);

    final categoryResult = await _categories.getById(transaction.categoryId);
    return switch (categoryResult) {
      Err<Category, Failure>(:final failure) => Result.failure(failure),
      Ok<Category, Failure>(:final value) =>
        value.kind != transaction.kind
            ? Result.failure(
                const ValidationFailure(
                  message:
                      'Choose a category that matches the transaction type.',
                  issue: ValidationIssue.categoryKindMismatch,
                  field: 'categoryId',
                ),
              )
            : await _repository.update(TransactionRules.normalize(transaction)),
    };
  }
}
