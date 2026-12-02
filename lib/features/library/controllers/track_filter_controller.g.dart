// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_filter_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel des filtres des morceaux, partagés par l'onglet Morceaux et la
/// recherche, et restaurés au redémarrage.

@ProviderFor(TrackFilterController)
final trackFilterControllerProvider = TrackFilterControllerProvider._();

/// ViewModel des filtres des morceaux, partagés par l'onglet Morceaux et la
/// recherche, et restaurés au redémarrage.
final class TrackFilterControllerProvider
    extends $StreamNotifierProvider<TrackFilterController, TrackFilter> {
  /// ViewModel des filtres des morceaux, partagés par l'onglet Morceaux et la
  /// recherche, et restaurés au redémarrage.
  TrackFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackFilterControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackFilterControllerHash();

  @$internal
  @override
  TrackFilterController create() => TrackFilterController();
}

String _$trackFilterControllerHash() =>
    r'554bc98509776c5034c2fe50272b7b9b587b8121';

/// ViewModel des filtres des morceaux, partagés par l'onglet Morceaux et la
/// recherche, et restaurés au redémarrage.

abstract class _$TrackFilterController extends $StreamNotifier<TrackFilter> {
  Stream<TrackFilter> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<TrackFilter>, TrackFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<TrackFilter>, TrackFilter>,
              AsyncValue<TrackFilter>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Genres et dossiers proposés par la feuille de filtres.

@ProviderFor(filterOptions)
final filterOptionsProvider = FilterOptionsProvider._();

/// Genres et dossiers proposés par la feuille de filtres.

final class FilterOptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<FilterOptions>,
          FilterOptions,
          Stream<FilterOptions>
        >
    with $FutureModifier<FilterOptions>, $StreamProvider<FilterOptions> {
  /// Genres et dossiers proposés par la feuille de filtres.
  FilterOptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filterOptionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filterOptionsHash();

  @$internal
  @override
  $StreamProviderElement<FilterOptions> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<FilterOptions> create(Ref ref) {
    return filterOptions(ref);
  }
}

String _$filterOptionsHash() => r'37c84a2958ba4f9d7a762915dbb2ee4a5cfa273b';
