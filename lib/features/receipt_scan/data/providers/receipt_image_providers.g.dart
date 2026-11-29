// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_image_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// App-private owner of captured receipt photos.

@ProviderFor(receiptImageStore)
final receiptImageStoreProvider = ReceiptImageStoreProvider._();

/// App-private owner of captured receipt photos.

final class ReceiptImageStoreProvider
    extends
        $FunctionalProvider<
          ReceiptImageStore,
          ReceiptImageStore,
          ReceiptImageStore
        >
    with $Provider<ReceiptImageStore> {
  /// App-private owner of captured receipt photos.
  ReceiptImageStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptImageStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptImageStoreHash();

  @$internal
  @override
  $ProviderElement<ReceiptImageStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceiptImageStore create(Ref ref) {
    return receiptImageStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptImageStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptImageStore>(value),
    );
  }
}

String _$receiptImageStoreHash() => r'72fd26302cf6bb8c68713fb32bce0b54843b01e4';
