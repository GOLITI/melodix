import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';

/// Enregistrement de la session de lecture (file, morceau courant,
/// position, modes), restaurée au relancement.
///
/// Les implémentations lèvent uniquement des `Failure`.
abstract interface class PlaybackSessionRepository {
  /// Session enregistrée, ou `null` si la file est vide.
  Future<PlaybackSession?> load();

  /// Remplace la file enregistrée.
  Future<void> saveQueue(List<Track> tracks, List<int> originalPositions);

  /// Enregistre le morceau courant, la position et les modes.
  Future<void> saveState({
    required int? currentIndex,
    required Duration position,
    required bool shuffle,
    required PlaybackRepeat repeatMode,
  });
}
