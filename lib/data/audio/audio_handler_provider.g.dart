// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_handler_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lecteur unique de l'application, enregistré auprès d'`audio_service`
/// (service de premier plan, notification, écran verrouillé, Bluetooth).
///
/// Initialisé une fois au démarrage (`main.dart`), puis restauré dans
/// l'état de la session précédente, égaliseur compris. Remplacé dans les
/// tests.

@ProviderFor(audioHandler)
final audioHandlerProvider = AudioHandlerProvider._();

/// Lecteur unique de l'application, enregistré auprès d'`audio_service`
/// (service de premier plan, notification, écran verrouillé, Bluetooth).
///
/// Initialisé une fois au démarrage (`main.dart`), puis restauré dans
/// l'état de la session précédente, égaliseur compris. Remplacé dans les
/// tests.

final class AudioHandlerProvider
    extends
        $FunctionalProvider<
          AsyncValue<MelodixAudioHandler>,
          MelodixAudioHandler,
          FutureOr<MelodixAudioHandler>
        >
    with
        $FutureModifier<MelodixAudioHandler>,
        $FutureProvider<MelodixAudioHandler> {
  /// Lecteur unique de l'application, enregistré auprès d'`audio_service`
  /// (service de premier plan, notification, écran verrouillé, Bluetooth).
  ///
  /// Initialisé une fois au démarrage (`main.dart`), puis restauré dans
  /// l'état de la session précédente, égaliseur compris. Remplacé dans les
  /// tests.
  AudioHandlerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioHandlerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioHandlerHash();

  @$internal
  @override
  $FutureProviderElement<MelodixAudioHandler> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MelodixAudioHandler> create(Ref ref) {
    return audioHandler(ref);
  }
}

String _$audioHandlerHash() => r'093af646228f55a6c5d554c3b8273366d75a9bf9';
