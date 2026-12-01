// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Use case providers of the budget feature.

@ProviderFor(watchBudgetSummaryUseCase)
final watchBudgetSummaryUseCaseProvider = WatchBudgetSummaryUseCaseProvider._();

/// Use case providers of the budget feature.

final class WatchBudgetSummaryUseCaseProvider
    extends
        $FunctionalProvider<
          WatchBudgetSummaryUseCase,
          WatchBudgetSummaryUseCase,
          WatchBudgetSummaryUseCase
        >
    with $Provider<WatchBudgetSummaryUseCase> {
  /// Use case providers of the budget feature.
  WatchBudgetSummaryUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchBudgetSummaryUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchBudgetSummaryUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchBudgetSummaryUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchBudgetSummaryUseCase create(Ref ref) {
    return watchBudgetSummaryUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchBudgetSummaryUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchBudgetSummaryUseCase>(value),
    );
  }
}

String _$watchBudgetSummaryUseCaseHash() =>
    r'f393da346228dd9382f05683e993b999f654bf04';

@ProviderFor(setCategoryBudgetUseCase)
final setCategoryBudgetUseCaseProvider = SetCategoryBudgetUseCaseProvider._();

final class SetCategoryBudgetUseCaseProvider
    extends
        $FunctionalProvider<
          SetCategoryBudgetUseCase,
          SetCategoryBudgetUseCase,
          SetCategoryBudgetUseCase
        >
    with $Provider<SetCategoryBudgetUseCase> {
  SetCategoryBudgetUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setCategoryBudgetUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setCategoryBudgetUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetCategoryBudgetUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetCategoryBudgetUseCase create(Ref ref) {
    return setCategoryBudgetUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetCategoryBudgetUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetCategoryBudgetUseCase>(value),
    );
  }
}

String _$setCategoryBudgetUseCaseHash() =>
    r'9d3480001758b8cc2c5986f212cafa6e714fcb7c';

@ProviderFor(deleteCategoryBudgetUseCase)
final deleteCategoryBudgetUseCaseProvider =
    DeleteCategoryBudgetUseCaseProvider._();

final class DeleteCategoryBudgetUseCaseProvider
    extends
        $FunctionalProvider<
          DeleteCategoryBudgetUseCase,
          DeleteCategoryBudgetUseCase,
          DeleteCategoryBudgetUseCase
        >
    with $Provider<DeleteCategoryBudgetUseCase> {
  DeleteCategoryBudgetUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteCategoryBudgetUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteCategoryBudgetUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteCategoryBudgetUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeleteCategoryBudgetUseCase create(Ref ref) {
    return deleteCategoryBudgetUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteCategoryBudgetUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteCategoryBudgetUseCase>(value),
    );
  }
}

String _$deleteCategoryBudgetUseCaseHash() =>
    r'82e8b279fa3ab8dae0c92cbebe2c55c3dd048a8e';

@ProviderFor(watchCategoryBudgetsUseCase)
final watchCategoryBudgetsUseCaseProvider =
    WatchCategoryBudgetsUseCaseProvider._();

final class WatchCategoryBudgetsUseCaseProvider
    extends
        $FunctionalProvider<
          WatchCategoryBudgetsUseCase,
          WatchCategoryBudgetsUseCase,
          WatchCategoryBudgetsUseCase
        >
    with $Provider<WatchCategoryBudgetsUseCase> {
  WatchCategoryBudgetsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchCategoryBudgetsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchCategoryBudgetsUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchCategoryBudgetsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchCategoryBudgetsUseCase create(Ref ref) {
    return watchCategoryBudgetsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchCategoryBudgetsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchCategoryBudgetsUseCase>(value),
    );
  }
}

String _$watchCategoryBudgetsUseCaseHash() =>
    r'5e30942cbb47b1a6c2f20db5747d63289c5f58ad';

/// The budget health of [period], with its limit summed from category budgets.
///
/// The read model is assembled by the use case from two reactive sources
/// (category budgets + transaction totals), so changes to either update this
/// stream without manual invalidation.

@ProviderFor(budgetSummary)
final budgetSummaryProvider = BudgetSummaryFamily._();

/// The budget health of [period], with its limit summed from category budgets.
///
/// The read model is assembled by the use case from two reactive sources
/// (category budgets + transaction totals), so changes to either update this
/// stream without manual invalidation.

final class BudgetSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<BudgetSummary>,
          BudgetSummary,
          Stream<BudgetSummary>
        >
    with $FutureModifier<BudgetSummary>, $StreamProvider<BudgetSummary> {
  /// The budget health of [period], with its limit summed from category budgets.
  ///
  /// The read model is assembled by the use case from two reactive sources
  /// (category budgets + transaction totals), so changes to either update this
  /// stream without manual invalidation.
  BudgetSummaryProvider._({
    required BudgetSummaryFamily super.from,
    required YearMonth super.argument,
  }) : super(
         retry: null,
         name: r'budgetSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$budgetSummaryHash();

  @override
  String toString() {
    return r'budgetSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<BudgetSummary> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<BudgetSummary> create(Ref ref) {
    final argument = this.argument as YearMonth;
    return budgetSummary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetSummaryHash() => r'caf8408855f727c0f2764ffd426dddfed8d185de';

/// The budget health of [period], with its limit summed from category budgets.
///
/// The read model is assembled by the use case from two reactive sources
/// (category budgets + transaction totals), so changes to either update this
/// stream without manual invalidation.

final class BudgetSummaryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<BudgetSummary>, YearMonth> {
  BudgetSummaryFamily._()
    : super(
        retry: null,
        name: r'budgetSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The budget health of [period], with its limit summed from category budgets.
  ///
  /// The read model is assembled by the use case from two reactive sources
  /// (category budgets + transaction totals), so changes to either update this
  /// stream without manual invalidation.

  BudgetSummaryProvider call(YearMonth period) =>
      BudgetSummaryProvider._(argument: period, from: this);

  @override
  String toString() => r'budgetSummaryProvider';
}

/// The category budgets of [period] with their live spending, auto-disposed
/// per month, following the same assembly as [budgetSummaryProvider].

@ProviderFor(categoryBudgets)
final categoryBudgetsProvider = CategoryBudgetsFamily._();

/// The category budgets of [period] with their live spending, auto-disposed
/// per month, following the same assembly as [budgetSummaryProvider].

final class CategoryBudgetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryBudgetSummary>>,
          List<CategoryBudgetSummary>,
          Stream<List<CategoryBudgetSummary>>
        >
    with
        $FutureModifier<List<CategoryBudgetSummary>>,
        $StreamProvider<List<CategoryBudgetSummary>> {
  /// The category budgets of [period] with their live spending, auto-disposed
  /// per month, following the same assembly as [budgetSummaryProvider].
  CategoryBudgetsProvider._({
    required CategoryBudgetsFamily super.from,
    required YearMonth super.argument,
  }) : super(
         retry: null,
         name: r'categoryBudgetsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$categoryBudgetsHash();

  @override
  String toString() {
    return r'categoryBudgetsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<CategoryBudgetSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryBudgetSummary>> create(Ref ref) {
    final argument = this.argument as YearMonth;
    return categoryBudgets(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryBudgetsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$categoryBudgetsHash() => r'74f2b88c9d0d33d8cb414f834cabe3cdafec6622';

/// The category budgets of [period] with their live spending, auto-disposed
/// per month, following the same assembly as [budgetSummaryProvider].

final class CategoryBudgetsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<CategoryBudgetSummary>>,
          YearMonth
        > {
  CategoryBudgetsFamily._()
    : super(
        retry: null,
        name: r'categoryBudgetsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The category budgets of [period] with their live spending, auto-disposed
  /// per month, following the same assembly as [budgetSummaryProvider].

  CategoryBudgetsProvider call(YearMonth period) =>
      CategoryBudgetsProvider._(argument: period, from: this);

  @override
  String toString() => r'categoryBudgetsProvider';
}
