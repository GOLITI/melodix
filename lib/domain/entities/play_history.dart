import 'package:melodix/domain/entities/track.dart';

/// Écoute à enregistrer dans l'historique.
final class ListenRecord {
  const ListenRecord({
    required this.trackId,
    required this.playedAt,
    required this.listened,
    this.completed = false,
  });

  final int trackId;

  /// Début de l'écoute.
  final DateTime playedAt;

  /// Temps réellement écouté (pauses et sauts exclus).
  final Duration listened;

  /// Morceau joué jusqu'à la fin.
  final bool completed;
}

/// Entrée de l'historique d'écoute.
final class PlayHistoryEntry {
  const PlayHistoryEntry({
    required this.id,
    required this.track,
    required this.playedAt,
    required this.listened,
    required this.completed,
  });

  final int id;
  final Track track;
  final DateTime playedAt;
  final Duration listened;
  final bool completed;
}

/// Écoutes d'une même journée, de la plus récente à la plus ancienne.
final class HistoryDay {
  const HistoryDay({required this.day, required this.entries});

  /// Minuit (heure locale) du jour.
  final DateTime day;
  final List<PlayHistoryEntry> entries;
}

/// Morceau et nombre d'écoutes (playlist système « Plus écoutés »).
final class PlayCount {
  const PlayCount({
    required this.track,
    required this.count,
    required this.lastPlayedAt,
  });

  final Track track;
  final int count;
  final DateTime lastPlayedAt;
}

/// Regroupe [entries] (de la plus récente à la plus ancienne) par jour local.
List<HistoryDay> groupByDay(List<PlayHistoryEntry> entries) {
  final days = <HistoryDay>[];
  for (final entry in entries) {
    final local = entry.playedAt.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    if (days.isNotEmpty && days.last.day == day) {
      days.last.entries.add(entry);
    } else {
      days.add(HistoryDay(day: day, entries: [entry]));
    }
  }
  return days;
}
