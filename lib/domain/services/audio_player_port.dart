/// Phase du moteur audio.
enum PlayerPhase { idle, loading, ready, completed }

/// État du moteur audio.
final class EngineState {
  const EngineState(this.phase, {required this.playing});

  final PlayerPhase phase;

  /// Vrai si la lecture est demandée (elle démarre une fois prêt).
  final bool playing;

  @override
  bool operator ==(Object other) =>
      other is EngineState && other.phase == phase && other.playing == playing;

  @override
  int get hashCode => Object.hash(phase, playing);
}

/// Moteur audio : lit un fichier à la fois. La file est gérée par le
/// domaine (`QueueManager`), pas par le moteur.
///
/// Lève uniquement des `Failure`.
abstract interface class AudioPlayerPort {
  Stream<EngineState> get stateStream;

  Stream<Duration> get positionStream;

  Duration get position;

  /// Charge [filePath] et retourne sa durée. Lève une `PlaybackFailure` si le
  /// fichier est absent ou illisible.
  Future<Duration?> load(
    String filePath, {
    Duration initialPosition = Duration.zero,
  });

  /// Démarre la lecture sans attendre sa fin.
  Future<void> play();

  Future<void> pause();

  Future<void> stop();

  Future<void> seek(Duration position);

  /// Volume de lecture, de 0 (muet) à 1 (plein).
  Future<void> setVolume(double volume);

  Future<void> dispose();
}
