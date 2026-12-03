import 'package:melodix/data/repositories/history_repository_impl.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'history_controllers.g.dart';

/// Historique d'écoute groupé par jour, du plus récent au plus ancien.
@riverpod
Stream<List<HistoryDay>> historyDays(Ref ref) =>
    ref.watch(historyRepositoryProvider).watchHistory().map(groupByDay);

/// Playlist système « Récemment écoutés ».
@riverpod
Stream<List<Track>> recentlyPlayed(Ref ref) =>
    ref.watch(historyRepositoryProvider).watchRecentlyPlayed();

/// Playlist système « Plus écoutés ».
@riverpod
Stream<List<PlayCount>> mostPlayed(Ref ref) =>
    ref.watch(historyRepositoryProvider).watchMostPlayed();

/// Commandes de l'historique. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.
@Riverpod(keepAlive: true)
class HistoryController extends _$HistoryController {
  @override
  void build() {}

  Future<void> delete(PlayHistoryEntry entry) =>
      ref.read(historyRepositoryProvider).deleteEntry(entry.id);

  /// Annule la suppression de [entry].
  Future<void> restore(PlayHistoryEntry entry) =>
      ref.read(historyRepositoryProvider).restoreEntry(entry);

  Future<void> clear() => ref.read(historyRepositoryProvider).clear();
}
