import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/search_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/search.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/repositories/search_repository.dart';
import 'package:melodix/domain/services/text_normalizer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_repository_impl.g.dart';

/// [SearchRepository] adossé à la base drift.
final class SearchRepositoryImpl implements SearchRepository {
  const SearchRepositoryImpl(this._dao, {this._clock = DateTime.now});

  /// Longueur maximale d'une recherche enregistrée.
  static const int maxQueryLength = 100;

  final SearchDao _dao;
  final DateTime Function() _clock;

  static const String _readError = 'Recherche impossible';
  static const String _writeError = 'Écriture de l’historique impossible';

  @override
  Future<SearchResults> search(
    String query, {
    TrackFilter filter = TrackFilter.none,
  }) => guardFailure(_readError, () => _dao.search(query, filter: filter));

  @override
  Stream<List<String>> watchHistory() =>
      guardFailureStream(_readError, _dao.watchHistory());

  @override
  Future<void> record(String query) {
    final cleaned = query.trim().replaceAll(_whitespace, ' ');
    if (normalizeText(cleaned).isEmpty) {
      return Future.value();
    }
    final stored = cleaned.length > maxQueryLength
        ? cleaned.substring(0, maxQueryLength)
        : cleaned;
    return guardFailure(_writeError, () => _dao.record(stored, _clock()));
  }

  @override
  Future<void> deleteHistoryEntry(String query) =>
      guardFailure(_writeError, () => _dao.deleteEntry(query));

  @override
  Future<void> clearHistory() => guardFailure(_writeError, _dao.clear);

  static final RegExp _whitespace = RegExp(r'\s+');
}

@Riverpod(keepAlive: true)
SearchRepository searchRepository(Ref ref) =>
    SearchRepositoryImpl(ref.watch(appDatabaseProvider).searchDao);
