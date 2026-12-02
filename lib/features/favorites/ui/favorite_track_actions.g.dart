// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_track_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Actions de morceau apportées par les favoris (F3) : une seule action,
/// dont le libellé et l'icône suivent l'état du morceau.

@ProviderFor(favoriteTrackActions)
final favoriteTrackActionsProvider = FavoriteTrackActionsProvider._();

/// Actions de morceau apportées par les favoris (F3) : une seule action,
/// dont le libellé et l'icône suivent l'état du morceau.

final class FavoriteTrackActionsProvider
    extends
        $FunctionalProvider<
          List<TrackAction>,
          List<TrackAction>,
          List<TrackAction>
        >
    with $Provider<List<TrackAction>> {
  /// Actions de morceau apportées par les favoris (F3) : une seule action,
  /// dont le libellé et l'icône suivent l'état du morceau.
  FavoriteTrackActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteTrackActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteTrackActionsHash();

  @$internal
  @override
  $ProviderElement<List<TrackAction>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackAction> create(Ref ref) {
    return favoriteTrackActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackAction>>(value),
    );
  }
}

String _$favoriteTrackActionsHash() =>
    r'bce0b4288d83ba59e68544a9685fb6c542fd557d';
