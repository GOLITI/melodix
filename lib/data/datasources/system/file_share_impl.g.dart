// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_share_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fileShare)
final fileShareProvider = FileShareProvider._();

final class FileShareProvider
    extends $FunctionalProvider<FileSharePort, FileSharePort, FileSharePort>
    with $Provider<FileSharePort> {
  FileShareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileShareProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileShareHash();

  @$internal
  @override
  $ProviderElement<FileSharePort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FileSharePort create(Ref ref) {
    return fileShare(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileSharePort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileSharePort>(value),
    );
  }
}

String _$fileShareHash() => r'9923d3febf8cdc025f8c94096f98fffd6e70e6d3';
