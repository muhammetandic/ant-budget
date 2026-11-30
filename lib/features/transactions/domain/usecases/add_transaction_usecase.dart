import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/categories/domain/repositories/category_repository.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:ant_budget/features/transactions/domain/usecases/transaction_rules.dart';
import 'package:ant_budget/features/transactions/domain/values/add_transaction_command.dart';

/// Validates an [AddTransactionCommand] and turns it into a stored transaction.
///
/// The form only collects strings; this use case decides whether they describe
/// a valid movement of money (the checks live in [TransactionRules], shared
/// with editing) and stores the trimmed entity.
final class AddTransactionUseCase {
  const AddTransactionUseCase(this._repository, this._categories);

  final TransactionRepository _repository;
  final CategoryRepository _categories;

  Future<Result<int, Failure>> call(AddTransactionCommand command) async {
    final draft = Transaction(
      amount: command.amount,
      categoryId: command.categoryId,
      occurredAt: command.occurredAt,
      kind: command.kind,
      description: command.description,
      source: command.source,
      receiptMerchant: command.receiptMerchant,
      receiptImagePath: command.receiptImagePath,
    );
    final rejection = TransactionRules.rejectionFor(draft);
    if (rejection != null) return Result.failure(rejection);

    final categoryResult = await _categories.getById(draft.categoryId);
    return switch (categoryResult) {
      Err<Category, Failure>(:final failure) => Result.failure(failure),
      Ok<Category, Failure>(:final value) =>
        value.kind != draft.kind
            ? Result.failure(
                const ValidationFailure(
                  message:
                      'Choose a category that matches the transaction type.',
                  issue: ValidationIssue.categoryKindMismatch,
                  field: 'categoryId',
                ),
              )
            : await _repository.save(TransactionRules.normalize(draft)),
    };
  }
}
