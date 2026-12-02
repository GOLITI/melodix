import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/search_history.dart';
import 'package:melodix/domain/entities/search.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/services/search_query.dart';

part 'search_dao.g.dart';

/// Recherche plein texte (`tracks_fts`) et recherches récentes.
@DriftAccessor(tables: [SearchHistory], include: {'../queries/search.drift'})
class SearchDao extends DatabaseAccessor<AppDatabase> with _$SearchDaoMixin {
  SearchDao(super.attachedDatabase);

  /// Nombre maximal de morceaux renvoyés.
  static const int trackLimit = 200;

  /// Nombre maximal d'albums et d'artistes renvoyés.
  static const int groupLimit = 50;

  /// Nombre de recherches récentes conservées.
  static const int historyLimit = 20;

  Future<SearchResults> search(
    String input, {
    TrackFilter filter = TrackFilter.none,
  }) async {
    final all = ftsMatchExpression(input);
    if (all == null) {
      return SearchResults.empty;
    }
    final library = attachedDatabase.libraryDao;
    final trackIds = await searchTrackIds(all, trackLimit).get();
    final albumIds = await searchAlbumIds(
      ftsMatchExpression(input, column: SearchColumn.album)!,
      groupLimit,
    ).get();
    final artistIds = await searchArtistIds(
      ftsMatchExpression(input, column: SearchColumn.artist)!,
      groupLimit,
    ).get();
    return SearchResults(
      tracks: await library.tracksByIds(trackIds, filter: filter),
      albums: await library.albumsByIds(albumIds),
      artists: await library.artistsByIds(artistIds),
    );
  }

  Stream<List<String>> watchHistory() =>
      (select(searchHistory)
            ..orderBy([(row) => OrderingTerm.desc(row.searchedAt)])
            ..limit(historyLimit))
          .map((row) => row.query)
          .watch();

  /// Ajoute ou remonte [query], puis ne garde que les [historyLimit] plus
  /// récentes.
  Future<void> record(String query, DateTime now) => transaction(() async {
    await into(searchHistory).insert(
      SearchHistoryCompanion.insert(query: query, searchedAt: now),
      onConflict: DoUpdate(
        (_) => SearchHistoryCompanion(searchedAt: Value(now)),
        target: [searchHistory.query],
      ),
    );
    final kept = selectOnly(searchHistory)
      ..addColumns([searchHistory.id])
      ..orderBy([OrderingTerm.desc(searchHistory.searchedAt)])
      ..limit(historyLimit);
    await (delete(
      searchHistory,
    )..where((row) => row.id.isNotInQuery(kept))).go();
  });

  Future<void> deleteEntry(String query) =>
      (delete(searchHistory)..where((row) => row.query.equals(query))).go();

  Future<void> clear() => delete(searchHistory).go();
}
