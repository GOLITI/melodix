import 'package:melodix/data/repositories/search_repository_impl.dart';
import 'package:melodix/domain/entities/search.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/features/library/controllers/track_filter_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_controllers.g.dart';

/// Délai de saisie avant de lancer la recherche.
const Duration searchDebounce = Duration(milliseconds: 150);

/// Saisie courante de l'écran de recherche.
@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;
}

/// Catégorie de résultats affichée.
@riverpod
class SelectedSearchCategory extends _$SelectedSearchCategory {
  @override
  SearchCategory build() => SearchCategory.all;

  void select(SearchCategory category) => state = category;
}

/// Résultats de la saisie courante, lancés [searchDebounce] après la
/// dernière frappe (une frappe plus rapide annule la recherche en attente),
/// filtrés comme l'onglet Morceaux.
@riverpod
Future<SearchResults> searchResults(Ref ref) async {
  final query = ref.watch(searchQueryProvider);
  final filter =
      ref.watch(trackFilterControllerProvider).value ?? TrackFilter.none;
  if (query.trim().isEmpty) {
    return SearchResults.empty;
  }
  await Future<void>.delayed(searchDebounce);
  if (!ref.mounted) {
    return SearchResults.empty;
  }
  return ref.watch(searchRepositoryProvider).search(query, filter: filter);
}

/// Recherches récentes.
@riverpod
Stream<List<String>> searchHistory(Ref ref) =>
    ref.watch(searchRepositoryProvider).watchHistory();
