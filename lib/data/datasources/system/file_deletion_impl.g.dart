// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_deletion_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fileDeletion)
final fileDeletionProvider = FileDeletionProvider._();

final class FileDeletionProvider
    extends
        $FunctionalProvider<
          FileDeletionPort,
          FileDeletionPort,
          FileDeletionPort
        >
    with $Provider<FileDeletionPort> {
  FileDeletionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileDeletionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileDeletionHash();

  @$internal
  @override
  $ProviderElement<FileDeletionPort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FileDeletionPort create(Ref ref) {
    return fileDeletion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileDeletionPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileDeletionPort>(value),
    );
  }
}

String _$fileDeletionHash() => r'73d073f7e236cabe373778c5da30e0d3b01f0818';
