// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Historique d'écoute groupé par jour, du plus récent au plus ancien.

@ProviderFor(historyDays)
final historyDaysProvider = HistoryDaysProvider._();

/// Historique d'écoute groupé par jour, du plus récent au plus ancien.

final class HistoryDaysProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HistoryDay>>,
          List<HistoryDay>,
          Stream<List<HistoryDay>>
        >
    with $FutureModifier<List<HistoryDay>>, $StreamProvider<List<HistoryDay>> {
  /// Historique d'écoute groupé par jour, du plus récent au plus ancien.
  HistoryDaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyDaysProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyDaysHash();

  @$internal
  @override
  $StreamProviderElement<List<HistoryDay>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<HistoryDay>> create(Ref ref) {
    return historyDays(ref);
  }
}

String _$historyDaysHash() => r'ef5b34c51a4617ef2dc965f28dfcef2b5c7231a3';

/// Playlist système « Récemment écoutés ».

@ProviderFor(recentlyPlayed)
final recentlyPlayedProvider = RecentlyPlayedProvider._();

/// Playlist système « Récemment écoutés ».

final class RecentlyPlayedProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  /// Playlist système « Récemment écoutés ».
  RecentlyPlayedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentlyPlayedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentlyPlayedHash();

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    return recentlyPlayed(ref);
  }
}

String _$recentlyPlayedHash() => r'51a2caed99e4398b61267899667bd2cba9aeaa67';

/// Playlist système « Plus écoutés ».

@ProviderFor(mostPlayed)
final mostPlayedProvider = MostPlayedProvider._();

/// Playlist système « Plus écoutés ».

final class MostPlayedProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlayCount>>,
          List<PlayCount>,
          Stream<List<PlayCount>>
        >
    with $FutureModifier<List<PlayCount>>, $StreamProvider<List<PlayCount>> {
  /// Playlist système « Plus écoutés ».
  MostPlayedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mostPlayedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mostPlayedHash();

  @$internal
  @override
  $StreamProviderElement<List<PlayCount>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PlayCount>> create(Ref ref) {
    return mostPlayed(ref);
  }
}

String _$mostPlayedHash() => r'c5ac35d5a29da387489075d0c192a0fd95befaad';

/// Commandes de l'historique. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.

@ProviderFor(HistoryController)
final historyControllerProvider = HistoryControllerProvider._();

/// Commandes de l'historique. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.
final class HistoryControllerProvider
    extends $NotifierProvider<HistoryController, void> {
  /// Commandes de l'historique. Une écriture qui échoue lève sa `Failure` à
  /// l'appelant, qui l'affiche.
  HistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyControllerHash();

  @$internal
  @override
  HistoryController create() => HistoryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$historyControllerHash() => r'915d1940ca41f121c66dab36f758323fd527034f';

/// Commandes de l'historique. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.

abstract class _$HistoryController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
