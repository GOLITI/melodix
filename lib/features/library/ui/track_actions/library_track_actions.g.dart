// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_track_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Actions de morceau apportées par la bibliothèque (F1, F9).

@ProviderFor(libraryTrackActions)
final libraryTrackActionsProvider = LibraryTrackActionsProvider._();

/// Actions de morceau apportées par la bibliothèque (F1, F9).

final class LibraryTrackActionsProvider
    extends
        $FunctionalProvider<
          List<TrackAction>,
          List<TrackAction>,
          List<TrackAction>
        >
    with $Provider<List<TrackAction>> {
  /// Actions de morceau apportées par la bibliothèque (F1, F9).
  LibraryTrackActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryTrackActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryTrackActionsHash();

  @$internal
  @override
  $ProviderElement<List<TrackAction>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackAction> create(Ref ref) {
    return libraryTrackActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackAction>>(value),
    );
  }
}

String _$libraryTrackActionsHash() =>
    r'f28de5ef0e5aebb57542583d186ddff3c55cabc2';
