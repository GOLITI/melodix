// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artwork_cache_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dossier des pochettes, créé au premier accès.

@ProviderFor(artworkDirectory)
final artworkDirectoryProvider = ArtworkDirectoryProvider._();

/// Dossier des pochettes, créé au premier accès.

final class ArtworkDirectoryProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// Dossier des pochettes, créé au premier accès.
  ArtworkDirectoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'artworkDirectoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$artworkDirectoryHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return artworkDirectory(ref);
  }
}

String _$artworkDirectoryHash() => r'd974a63765a445aba1646c233a8b5a75206dc905';

@ProviderFor(artworkCache)
final artworkCacheProvider = ArtworkCacheProvider._();

final class ArtworkCacheProvider
    extends $FunctionalProvider<ArtworkCache, ArtworkCache, ArtworkCache>
    with $Provider<ArtworkCache> {
  ArtworkCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'artworkCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$artworkCacheHash();

  @$internal
  @override
  $ProviderElement<ArtworkCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ArtworkCache create(Ref ref) {
    return artworkCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArtworkCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArtworkCache>(value),
    );
  }
}

String _$artworkCacheHash() => r'f6e62016ff471731c512b4e953de17a7eb701fc1';
