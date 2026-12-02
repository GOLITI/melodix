import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/search.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/repositories/search_repository.dart';
import 'package:melodix/domain/services/search_query.dart';
import 'package:melodix/domain/services/text_normalizer.dart';

import 'library_fakes.dart';

/// Recherche en mémoire : un résultat correspond si chaque mot de la saisie
/// commence un mot du titre, de l'artiste ou de l'album (comme FTS5).
final class FakeSearchRepository implements SearchRepository {
  FakeSearchRepository({
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
    List<String> history = const [],
  }) : _history = List.of(history);

  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;
  final List<String> _history;
  final StreamController<void> _changes = StreamController.broadcast();

  /// Recherches lancées, dans l'ordre.
  final List<String> queries = [];

  /// Erreur levée par la prochaine recherche.
  Failure? error;

  List<String> get history => List.unmodifiable(_history);

  static bool _matches(String input, List<String> fields) {
    final words = [
      for (final field in fields) ...searchTokens(normalizeText(field)),
    ];
    return searchTokens(input)
        .every((token) => words.any((word) => word.startsWith(token)));
  }

  @override
  Future<SearchResults> search(
    String query, {
    TrackFilter filter = TrackFilter.none,
  }) async {
    queries.add(query);
    if (error case final failure?) {
      throw failure;
    }
    return SearchResults(
      tracks: [
        for (final track in tracks)
          if (_matches(query, [
                track.title,
                track.artistName,
                track.albumTitle,
              ]) &&
              matchesFilter(track, filter))
            track,
      ],
      albums: [
        for (final album in albums)
          if (_matches(query, [album.title])) album,
      ],
      artists: [
        for (final artist in artists)
          if (_matches(query, [artist.name])) artist,
      ],
    );
  }

  @override
  Stream<List<String>> watchHistory() async* {
    yield List.of(_history);
    await for (final _ in _changes.stream) {
      yield List.of(_history);
    }
  }

  @override
  Future<void> record(String query) async {
    _history
      ..remove(query)
      ..insert(0, query);
    _changes.add(null);
  }

  @override
  Future<void> deleteHistoryEntry(String query) async {
    _history.remove(query);
    _changes.add(null);
  }

  @override
  Future<void> clearHistory() async {
    _history.clear();
    _changes.add(null);
  }
}
