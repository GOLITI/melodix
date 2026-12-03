/// État du minuteur de sommeil, affiché par l'interface.
sealed class SleepTimerStatus {
  const SleepTimerStatus();
}

/// Aucun minuteur.
final class SleepTimerOff extends SleepTimerStatus {
  const SleepTimerOff();

  @override
  bool operator ==(Object other) => other is SleepTimerOff;

  @override
  int get hashCode => (SleepTimerOff).hashCode;
}

/// Arrêt de la lecture dans [remaining] (sur une durée choisie [total]).
final class SleepTimerCountdown extends SleepTimerStatus {
  const SleepTimerCountdown({required this.remaining, required this.total});

  /// Temps restant, arrondi à la seconde supérieure.
  final Duration remaining;
  final Duration total;

  /// Part écoulée, de 0 à 1.
  double get progress => total <= Duration.zero
      ? 1
      : 1 - remaining.inMilliseconds / total.inMilliseconds;

  @override
  bool operator ==(Object other) =>
      other is SleepTimerCountdown &&
      other.remaining == remaining &&
      other.total == total;

  @override
  int get hashCode => Object.hash(remaining, total);
}

/// Arrêt de la lecture à la fin du morceau en cours.
final class SleepTimerEndOfTrack extends SleepTimerStatus {
  const SleepTimerEndOfTrack();

  @override
  bool operator ==(Object other) => other is SleepTimerEndOfTrack;

  @override
  int get hashCode => (SleepTimerEndOfTrack).hashCode;
}
