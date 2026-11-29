// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The application's [GoRouter] configuration.
///
/// The four main tabs live inside a [ShellRoute] so the bottom bar survives tab
/// switches. Secondary screens and creation/scanning flows sit outside it.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// The application's [GoRouter] configuration.
///
/// The four main tabs live inside a [ShellRoute] so the bottom bar survives tab
/// switches. Secondary screens and creation/scanning flows sit outside it.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The application's [GoRouter] configuration.
  ///
  /// The four main tabs live inside a [ShellRoute] so the bottom bar survives tab
  /// switches. Secondary screens and creation/scanning flows sit outside it.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'5668acefe925819d710a7c47241910035dd7aa7f';
