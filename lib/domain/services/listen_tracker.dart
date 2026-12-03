/// Événement émis par [ListenTracker].
sealed class ListenEvent {
  const ListenEvent();
}

/// Le seuil d'écoute vient d'être franchi : l'écoute est comptée.
final class ListenQualified extends ListenEvent {
  const ListenQualified({
    required this.trackId,
    required this.startedAt,
    required this.listened,
  });

  final int trackId;
  final DateTime startedAt;
  final Duration listened;
}

/// Fin d'une écoute comptée : temps écouté final et fin du morceau atteinte.
final class ListenFinished extends ListenEvent {
  const ListenFinished({
    required this.trackId,
    required this.listened,
    required this.completed,
  });

  final int trackId;
  final Duration listened;
  final bool completed;
}

/// Règle de comptage des écoutes (F7).
///
/// Une session commence à chaque chargement d'un morceau, y compris à
/// chaque tour d'une répétition. Seul le temps de lecture effective
/// compte : les pauses et les sauts dans le morceau n'ajoutent rien, et une
/// pause suivie d'une reprise reste la même écoute. L'écoute est comptée,
/// une seule fois par session, dès que [thresholdFor] est atteint.
final class ListenTracker {
  ListenTracker({required this._onEvent, this._clock = DateTime.now});

  /// Durée d'écoute suffisante quelle que soit la longueur du morceau.
  static const Duration minimum = Duration(seconds: 30);

  final void Function(ListenEvent event) _onEvent;
  final DateTime Function() _clock;

  _Session? _session;

  /// Seuil de comptage : 30 secondes, ou la moitié d'un morceau plus court.
  static Duration thresholdFor(Duration duration) {
    final half = duration ~/ 2;
    return duration > Duration.zero && half < minimum ? half : minimum;
  }

  /// Démarre la session de [trackId] ; termine la précédente.
  void start(int trackId, Duration duration) {
    finish();
    _session = _Session(trackId, thresholdFor(duration));
  }

  /// Lecture effective ([playing]) ou interrompue (pause, chargement, fin).
  void setPlaying({required bool playing}) {
    final session = _session;
    if (session == null) {
      return;
    }
    final now = _clock();
    if (playing) {
      session.startedAt ??= now;
      session.playingSince ??= now;
      return;
    }
    session.pause(now);
    _check(session, now);
  }

  /// Vérifie le seuil pendant la lecture (appelé à chaque avancée).
  void tick() {
    final session = _session;
    if (session != null) {
      _check(session, _clock());
    }
  }

  /// Termine la session en cours. [completed] : le morceau est allé au bout.
  void finish({bool completed = false}) {
    final session = _session;
    if (session == null) {
      return;
    }
    _session = null;
    final now = _clock();
    session.pause(now);
    _check(session, now);
    if (session.qualified) {
      _onEvent(
        ListenFinished(
          trackId: session.trackId,
          listened: session.listened,
          completed: completed,
        ),
      );
    }
  }

  void _check(_Session session, DateTime now) {
    if (session.qualified) {
      return;
    }
    final listened = session.listenedAt(now);
    if (listened < session.threshold) {
      return;
    }
    session.qualified = true;
    _onEvent(
      ListenQualified(
        trackId: session.trackId,
        startedAt: session.startedAt ?? now,
        listened: listened,
      ),
    );
  }
}

final class _Session {
  _Session(this.trackId, this.threshold);

  final int trackId;
  final Duration threshold;
  DateTime? startedAt;
  DateTime? playingSince;
  Duration listened = Duration.zero;
  bool qualified = false;

  Duration listenedAt(DateTime now) {
    final since = playingSince;
    return since == null ? listened : listened + now.difference(since);
  }

  void pause(DateTime now) {
    listened = listenedAt(now);
    playingSince = null;
  }
}
