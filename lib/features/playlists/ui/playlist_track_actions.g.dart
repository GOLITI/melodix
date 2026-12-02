// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_track_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Actions de morceau apportées par les playlists (F4).

@ProviderFor(playlistTrackActions)
final playlistTrackActionsProvider = PlaylistTrackActionsProvider._();

/// Actions de morceau apportées par les playlists (F4).

final class PlaylistTrackActionsProvider
    extends
        $FunctionalProvider<
          List<TrackAction>,
          List<TrackAction>,
          List<TrackAction>
        >
    with $Provider<List<TrackAction>> {
  /// Actions de morceau apportées par les playlists (F4).
  PlaylistTrackActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistTrackActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistTrackActionsHash();

  @$internal
  @override
  $ProviderElement<List<TrackAction>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackAction> create(Ref ref) {
    return playlistTrackActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackAction>>(value),
    );
  }
}

String _$playlistTrackActionsHash() =>
    r'20b509419a270f2f5329ae20131942cb52571ee5';
