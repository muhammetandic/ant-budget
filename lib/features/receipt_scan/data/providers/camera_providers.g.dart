// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Camera service instance shared by the capture screen.

@ProviderFor(cameraService)
final cameraServiceProvider = CameraServiceProvider._();

/// Camera service instance shared by the capture screen.

final class CameraServiceProvider
    extends $FunctionalProvider<CameraService, CameraService, CameraService>
    with $Provider<CameraService> {
  /// Camera service instance shared by the capture screen.
  CameraServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cameraServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cameraServiceHash();

  @$internal
  @override
  $ProviderElement<CameraService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CameraService create(Ref ref) {
    return cameraService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CameraService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CameraService>(value),
    );
  }
}

String _$cameraServiceHash() => r'29707a14aaa7f860dbb223dd7a176af84add6607';

/// Preview adapter for [service].

@ProviderFor(cameraPreviewBuilder)
final cameraPreviewBuilderProvider = CameraPreviewBuilderFamily._();

/// Preview adapter for [service].

final class CameraPreviewBuilderProvider
    extends
        $FunctionalProvider<
          CameraPreviewBuilder,
          CameraPreviewBuilder,
          CameraPreviewBuilder
        >
    with $Provider<CameraPreviewBuilder> {
  /// Preview adapter for [service].
  CameraPreviewBuilderProvider._({
    required CameraPreviewBuilderFamily super.from,
    required CameraService super.argument,
  }) : super(
         retry: null,
         name: r'cameraPreviewBuilderProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$cameraPreviewBuilderHash();

  @override
  String toString() {
    return r'cameraPreviewBuilderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<CameraPreviewBuilder> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CameraPreviewBuilder create(Ref ref) {
    final argument = this.argument as CameraService;
    return cameraPreviewBuilder(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CameraPreviewBuilder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CameraPreviewBuilder>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CameraPreviewBuilderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cameraPreviewBuilderHash() =>
    r'4172cf97b0edc714d2f7c04a27163a1e720e501f';

/// Preview adapter for [service].

final class CameraPreviewBuilderFamily extends $Family
    with $FunctionalFamilyOverride<CameraPreviewBuilder, CameraService> {
  CameraPreviewBuilderFamily._()
    : super(
        retry: null,
        name: r'cameraPreviewBuilderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Preview adapter for [service].

  CameraPreviewBuilderProvider call(CameraService service) =>
      CameraPreviewBuilderProvider._(argument: service, from: this);

  @override
  String toString() => r'cameraPreviewBuilderProvider';
}
