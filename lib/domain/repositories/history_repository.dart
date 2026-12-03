import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';

/// Historique d'écoute et playlists système qui en découlent.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class HistoryRepository {
  /// Enregistre une écoute ; retourne l'identifiant de l'entrée.
  Future<int> record(ListenRecord listen);

  /// Met à jour le temps écouté et la fin de morceau d'une entrée.
  Future<void> updateListen(
    int entryId, {
    required Duration listened,
    required bool completed,
  });

  /// Écoutes, de la plus récente à la plus ancienne.
  Stream<List<PlayHistoryEntry>> watchHistory();

  Future<void> deleteEntry(int entryId);

  /// Réinsère une entrée supprimée (annulation).
  Future<void> restoreEntry(PlayHistoryEntry entry);

  /// Vide l'historique.
  Future<void> clear();

  /// « Récemment écoutés » : morceaux distincts, du plus récemment écouté
  /// au plus ancien.
  Stream<List<Track>> watchRecentlyPlayed({int limit});

  /// « Plus écoutés » : morceaux par nombre d'écoutes décroissant, puis par
  /// dernière écoute.
  Stream<List<PlayCount>> watchMostPlayed({int limit});
}
