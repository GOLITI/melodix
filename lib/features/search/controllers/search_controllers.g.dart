// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saisie courante de l'écran de recherche.

@ProviderFor(SearchQuery)
final searchQueryProvider = SearchQueryProvider._();

/// Saisie courante de l'écran de recherche.
final class SearchQueryProvider extends $NotifierProvider<SearchQuery, String> {
  /// Saisie courante de l'écran de recherche.
  SearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchQueryHash();

  @$internal
  @override
  SearchQuery create() => SearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$searchQueryHash() => r'286abcff51dc844febe02639bb2e883ccab22cfd';

/// Saisie courante de l'écran de recherche.

abstract class _$SearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Catégorie de résultats affichée.

@ProviderFor(SelectedSearchCategory)
final selectedSearchCategoryProvider = SelectedSearchCategoryProvider._();

/// Catégorie de résultats affichée.
final class SelectedSearchCategoryProvider
    extends $NotifierProvider<SelectedSearchCategory, SearchCategory> {
  /// Catégorie de résultats affichée.
  SelectedSearchCategoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedSearchCategoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedSearchCategoryHash();

  @$internal
  @override
  SelectedSearchCategory create() => SelectedSearchCategory();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchCategory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchCategory>(value),
    );
  }
}

String _$selectedSearchCategoryHash() =>
    r'b0a6f4b1dc9278cfca593641f69d046bfa0b29c7';

/// Catégorie de résultats affichée.

abstract class _$SelectedSearchCategory extends $Notifier<SearchCategory> {
  SearchCategory build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchCategory, SearchCategory>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchCategory, SearchCategory>,
              SearchCategory,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Résultats de la saisie courante, lancés [searchDebounce] après la
/// dernière frappe (une frappe plus rapide annule la recherche en attente),
/// filtrés comme l'onglet Morceaux.

@ProviderFor(searchResults)
final searchResultsProvider = SearchResultsProvider._();

/// Résultats de la saisie courante, lancés [searchDebounce] après la
/// dernière frappe (une frappe plus rapide annule la recherche en attente),
/// filtrés comme l'onglet Morceaux.

final class SearchResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SearchResults>,
          SearchResults,
          FutureOr<SearchResults>
        >
    with $FutureModifier<SearchResults>, $FutureProvider<SearchResults> {
  /// Résultats de la saisie courante, lancés [searchDebounce] après la
  /// dernière frappe (une frappe plus rapide annule la recherche en attente),
  /// filtrés comme l'onglet Morceaux.
  SearchResultsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchResultsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchResultsHash();

  @$internal
  @override
  $FutureProviderElement<SearchResults> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SearchResults> create(Ref ref) {
    return searchResults(ref);
  }
}

String _$searchResultsHash() => r'c571cf7a340d0e708c650f474a1d6765c25208b4';

/// Recherches récentes.

@ProviderFor(searchHistory)
final searchHistoryProvider = SearchHistoryProvider._();

/// Recherches récentes.

final class SearchHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  /// Recherches récentes.
  SearchHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchHistoryHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return searchHistory(ref);
  }
}

String _$searchHistoryHash() => r'a2833e373e0f19c9bfa67221078b275179e6a0b8';
