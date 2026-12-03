// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_effects_track_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Actions de morceau apportées par l'audio avancé (F10) : le minuteur de
/// sommeil, après les actions de lecture.

@ProviderFor(audioEffectsTrackActions)
final audioEffectsTrackActionsProvider = AudioEffectsTrackActionsProvider._();

/// Actions de morceau apportées par l'audio avancé (F10) : le minuteur de
/// sommeil, après les actions de lecture.

final class AudioEffectsTrackActionsProvider
    extends
        $FunctionalProvider<
          List<TrackAction>,
          List<TrackAction>,
          List<TrackAction>
        >
    with $Provider<List<TrackAction>> {
  /// Actions de morceau apportées par l'audio avancé (F10) : le minuteur de
  /// sommeil, après les actions de lecture.
  AudioEffectsTrackActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioEffectsTrackActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioEffectsTrackActionsHash();

  @$internal
  @override
  $ProviderElement<List<TrackAction>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackAction> create(Ref ref) {
    return audioEffectsTrackActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackAction>>(value),
    );
  }
}

String _$audioEffectsTrackActionsHash() =>
    r'8f057c4cdf9b92bcaab6bf9c7110b87e737b7165';
