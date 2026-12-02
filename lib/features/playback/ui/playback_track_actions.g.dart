// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_track_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Actions de morceau apportées par la lecture (F2), en tête de feuille.

@ProviderFor(playbackTrackActions)
final playbackTrackActionsProvider = PlaybackTrackActionsProvider._();

/// Actions de morceau apportées par la lecture (F2), en tête de feuille.

final class PlaybackTrackActionsProvider
    extends
        $FunctionalProvider<
          List<TrackAction>,
          List<TrackAction>,
          List<TrackAction>
        >
    with $Provider<List<TrackAction>> {
  /// Actions de morceau apportées par la lecture (F2), en tête de feuille.
  PlaybackTrackActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackTrackActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackTrackActionsHash();

  @$internal
  @override
  $ProviderElement<List<TrackAction>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackAction> create(Ref ref) {
    return playbackTrackActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackAction>>(value),
    );
  }
}

String _$playbackTrackActionsHash() =>
    r'dc5e9f23c72bec1cdf02ec696dafec0516b5c566';
