// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_system_audio_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(audioScannerService)
final audioScannerServiceProvider = AudioScannerServiceProvider._();

final class AudioScannerServiceProvider
    extends
        $FunctionalProvider<
          AudioScannerService,
          AudioScannerService,
          AudioScannerService
        >
    with $Provider<AudioScannerService> {
  AudioScannerServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioScannerServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioScannerServiceHash();

  @$internal
  @override
  $ProviderElement<AudioScannerService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AudioScannerService create(Ref ref) {
    return audioScannerService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioScannerService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioScannerService>(value),
    );
  }
}

String _$audioScannerServiceHash() =>
    r'f854609ff0d291e76c842fe09681c0f9da50157a';
