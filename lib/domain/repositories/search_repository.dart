import 'package:melodix/domain/entities/search.dart';
import 'package:melodix/domain/entities/track_filter.dart';

/// Recherche plein texte et recherches récentes.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class SearchRepository {
  /// Morceaux, albums et artistes correspondant à [query] (insensible à la
  /// casse et aux accents). Les morceaux respectent [filter].
  Future<SearchResults> search(
    String query, {
    TrackFilter filter = TrackFilter.none,
  });

  /// Recherches récentes, de la plus récente à la plus ancienne.
  Stream<List<String>> watchHistory();

  /// Enregistre [query] (une requête déjà présente remonte en tête).
  Future<void> record(String query);

  Future<void> deleteHistoryEntry(String query);

  Future<void> clearHistory();
}
