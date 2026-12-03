import 'package:melodix/domain/entities/sleep_timer.dart';

/// Règles du minuteur de sommeil : échéance, temps restant et baisse
/// progressive du volume avant l'arrêt.
///
/// Le temps est lu sur l'horloge (et non compté par tics) : l'échéance
/// reste exacte même si les tics sont retardés (écran éteint).
final class SleepTimer {
  SleepTimer({this._clock = DateTime.now});

  /// Durée de la baisse progressive du volume avant l'arrêt.
  static const Duration fadeDuration = Duration(seconds: 30);

  final DateTime Function() _clock;
  DateTime? _endsAt;
  Duration _total = Duration.zero;
  bool _endOfTrack = false;

  bool get isActive => _endsAt != null || _endOfTrack;

  /// Vrai en mode « fin du morceau ».
  bool get isEndOfTrack => _endOfTrack;

  /// Arrêt dans [duration] (remplace le minuteur en cours).
  void start(Duration duration) {
    _endsAt = _clock().add(duration);
    _total = duration;
    _endOfTrack = false;
  }

  /// Arrêt à la fin du morceau en cours (remplace le minuteur en cours).
  void startEndOfTrack() {
    _endsAt = null;
    _endOfTrack = true;
  }

  void cancel() {
    _endsAt = null;
    _endOfTrack = false;
  }

  Duration? get _remaining {
    final endsAt = _endsAt;
    if (endsAt == null) {
      return null;
    }
    final left = endsAt.difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }

  /// Vrai quand l'échéance d'un compte à rebours est atteinte.
  bool get isDue => _remaining == Duration.zero;

  SleepTimerStatus get status {
    if (_endOfTrack) {
      return const SleepTimerEndOfTrack();
    }
    final remaining = _remaining;
    if (remaining == null) {
      return const SleepTimerOff();
    }
    return SleepTimerCountdown(
      remaining: Duration(seconds: (remaining.inMilliseconds / 1000).ceil()),
      total: _total,
    );
  }

  /// Volume (de 0 à 1) : plein, puis décroissant pendant [fadeDuration]
  /// avant l'arrêt. En mode « fin du morceau », [trackRemaining] est le
  /// temps restant du morceau (inconnu : plein volume).
  double volume({Duration? trackRemaining}) {
    final left = _endOfTrack ? trackRemaining : _remaining;
    if (left == null || left >= fadeDuration) {
      return 1;
    }
    if (left <= Duration.zero) {
      return 0;
    }
    return left.inMilliseconds / fadeDuration.inMilliseconds;
  }
}
