import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/history_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/history_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'history_repository_impl.g.dart';

/// [HistoryRepository] adossé à la base drift.
final class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this._dao);

  /// Nombre d'écoutes affichées dans l'écran Historique.
  static const int historyLimit = 1000;

  /// Taille des playlists « Récemment écoutés » et « Plus écoutés ».
  static const int systemPlaylistLimit = 50;

  final HistoryDao _dao;

  static const String _readError = 'Lecture de l’historique impossible';
  static const String _writeError = 'Écriture de l’historique impossible';

  @override
  Future<int> record(ListenRecord listen) =>
      guardFailure(_writeError, () => _dao.insert(listen));

  @override
  Future<void> updateListen(
    int entryId, {
    required Duration listened,
    required bool completed,
  }) => guardFailure(
    _writeError,
    () => _dao.updateListen(entryId, listened: listened, completed: completed),
  );

  @override
  Stream<List<PlayHistoryEntry>> watchHistory() =>
      guardFailureStream(_readError, _dao.watchHistory(historyLimit));

  @override
  Future<void> deleteEntry(int entryId) =>
      guardFailure(_writeError, () => _dao.deleteEntry(entryId));

  @override
  Future<void> restoreEntry(PlayHistoryEntry entry) =>
      guardFailure(_writeError, () => _dao.restore(entry));

  @override
  Future<void> clear() => guardFailure(_writeError, _dao.clear);

  @override
  Stream<List<Track>> watchRecentlyPlayed({int limit = systemPlaylistLimit}) =>
      guardFailureStream(_readError, _dao.watchRecentlyPlayed(limit));

  @override
  Stream<List<PlayCount>> watchMostPlayed({int limit = systemPlaylistLimit}) =>
      guardFailureStream(_readError, _dao.watchMostPlayed(limit));
}

@Riverpod(keepAlive: true)
HistoryRepository historyRepository(Ref ref) =>
    HistoryRepositoryImpl(ref.watch(appDatabaseProvider).historyDao);
