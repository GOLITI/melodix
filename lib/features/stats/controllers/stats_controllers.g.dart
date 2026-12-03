// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Horloge des statistiques (remplacée dans les tests).

@ProviderFor(statsClock)
final statsClockProvider = StatsClockProvider._();

/// Horloge des statistiques (remplacée dans les tests).

final class StatsClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// Horloge des statistiques (remplacée dans les tests).
  StatsClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsClockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsClockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return statsClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$statsClockHash() => r'66fd88c14cd2db682223925bad67b31a4f5290cf';

/// Choix de la période et navigation ◀ ▶.

@ProviderFor(StatsSelectionController)
final statsSelectionControllerProvider = StatsSelectionControllerProvider._();

/// Choix de la période et navigation ◀ ▶.
final class StatsSelectionControllerProvider
    extends $NotifierProvider<StatsSelectionController, StatsSelection> {
  /// Choix de la période et navigation ◀ ▶.
  StatsSelectionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsSelectionControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsSelectionControllerHash();

  @$internal
  @override
  StatsSelectionController create() => StatsSelectionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatsSelection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatsSelection>(value),
    );
  }
}

String _$statsSelectionControllerHash() =>
    r'a7ed57a07247c91d063db3c7ec538285e5c87231';

/// Choix de la période et navigation ◀ ▶.

abstract class _$StatsSelectionController extends $Notifier<StatsSelection> {
  StatsSelection build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StatsSelection, StatsSelection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StatsSelection, StatsSelection>,
              StatsSelection,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Choix du classement : catégorie et critère.

@ProviderFor(TopSelectionController)
final topSelectionControllerProvider = TopSelectionControllerProvider._();

/// Choix du classement : catégorie et critère.
final class TopSelectionControllerProvider
    extends $NotifierProvider<TopSelectionController, TopSelection> {
  /// Choix du classement : catégorie et critère.
  TopSelectionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'topSelectionControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$topSelectionControllerHash();

  @$internal
  @override
  TopSelectionController create() => TopSelectionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TopSelection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TopSelection>(value),
    );
  }
}

String _$topSelectionControllerHash() =>
    r'84b8841470f6918ad57ea98ca38133b212318ff7';

/// Choix du classement : catégorie et critère.

abstract class _$TopSelectionController extends $Notifier<TopSelection> {
  TopSelection build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TopSelection, TopSelection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TopSelection, TopSelection>,
              TopSelection,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Date de la première écoute (période « Tout »).

@ProviderFor(firstListen)
final firstListenProvider = FirstListenProvider._();

/// Date de la première écoute (période « Tout »).

final class FirstListenProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime?>, DateTime?, Stream<DateTime?>>
    with $FutureModifier<DateTime?>, $StreamProvider<DateTime?> {
  /// Date de la première écoute (période « Tout »).
  FirstListenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firstListenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firstListenHash();

  @$internal
  @override
  $StreamProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime?> create(Ref ref) {
    return firstListen(ref);
  }
}

String _$firstListenHash() => r'0dcf8e11a2f0a916f7858dbb03a1d2249cfe6f0e';

/// Fenêtre de dates de la période choisie.

@ProviderFor(statsWindow)
final statsWindowProvider = StatsWindowProvider._();

/// Fenêtre de dates de la période choisie.

final class StatsWindowProvider
    extends
        $FunctionalProvider<
          AsyncValue<StatsWindow>,
          StatsWindow,
          FutureOr<StatsWindow>
        >
    with $FutureModifier<StatsWindow>, $FutureProvider<StatsWindow> {
  /// Fenêtre de dates de la période choisie.
  StatsWindowProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsWindowProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsWindowHash();

  @$internal
  @override
  $FutureProviderElement<StatsWindow> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StatsWindow> create(Ref ref) {
    return statsWindow(ref);
  }
}

String _$statsWindowHash() => r'a18f0a41a828ff69aefec78896619eae40e9344d';

/// Totaux et graphique de la période choisie.

@ProviderFor(statsSummary)
final statsSummaryProvider = StatsSummaryProvider._();

/// Totaux et graphique de la période choisie.

final class StatsSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ListeningSummary>,
          ListeningSummary,
          Stream<ListeningSummary>
        >
    with $FutureModifier<ListeningSummary>, $StreamProvider<ListeningSummary> {
  /// Totaux et graphique de la période choisie.
  StatsSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsSummaryHash();

  @$internal
  @override
  $StreamProviderElement<ListeningSummary> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ListeningSummary> create(Ref ref) {
    return statsSummary(ref);
  }
}

String _$statsSummaryHash() => r'e67643fb7c946545d87a3fb4174d6153be4a0267';

/// Classement de la période choisie.

@ProviderFor(statsTop)
final statsTopProvider = StatsTopProvider._();

/// Classement de la période choisie.

final class StatsTopProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TopItem>>,
          List<TopItem>,
          Stream<List<TopItem>>
        >
    with $FutureModifier<List<TopItem>>, $StreamProvider<List<TopItem>> {
  /// Classement de la période choisie.
  StatsTopProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsTopProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsTopHash();

  @$internal
  @override
  $StreamProviderElement<List<TopItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TopItem>> create(Ref ref) {
    return statsTop(ref);
  }
}

String _$statsTopHash() => r'3d27e9de673352344c9b2081601c734832c42fbf';
