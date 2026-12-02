// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_session_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(playbackSessionRepository)
final playbackSessionRepositoryProvider = PlaybackSessionRepositoryProvider._();

final class PlaybackSessionRepositoryProvider
    extends
        $FunctionalProvider<
          PlaybackSessionRepository,
          PlaybackSessionRepository,
          PlaybackSessionRepository
        >
    with $Provider<PlaybackSessionRepository> {
  PlaybackSessionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackSessionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackSessionRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlaybackSessionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlaybackSessionRepository create(Ref ref) {
    return playbackSessionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaybackSessionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaybackSessionRepository>(value),
    );
  }
}

String _$playbackSessionRepositoryHash() =>
    r'3b028b12a6e2b05367f493179500d8a619906c37';
