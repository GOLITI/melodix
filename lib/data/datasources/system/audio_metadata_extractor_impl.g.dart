// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_metadata_extractor_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(metadataExtractor)
final metadataExtractorProvider = MetadataExtractorProvider._();

final class MetadataExtractorProvider
    extends
        $FunctionalProvider<
          MetadataExtractor,
          MetadataExtractor,
          MetadataExtractor
        >
    with $Provider<MetadataExtractor> {
  MetadataExtractorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metadataExtractorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metadataExtractorHash();

  @$internal
  @override
  $ProviderElement<MetadataExtractor> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MetadataExtractor create(Ref ref) {
    return metadataExtractor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MetadataExtractor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MetadataExtractor>(value),
    );
  }
}

String _$metadataExtractorHash() => r'78ddde14e47e2e7043abc9db74610a57a41620cb';
