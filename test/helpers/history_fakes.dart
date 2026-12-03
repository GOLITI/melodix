import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/history_repository.dart';

/// Historique d'écoute en mémoire, à flux réactifs comme la base.
final class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository({List<PlayHistoryEntry> entries = const []})
    : _entries = List.of(entries) {
    _nextId = _entries.fold(0, (max, e) => e.id > max ? e.id : max) + 1;
  }

  /// Retrouve un morceau par son identifiant.
  Track? Function(int trackId) lookup = (_) => null;

  final List<PlayHistoryEntry> _entries;
  late int _nextId;
  final StreamController<void> _changes = StreamController.broadcast();

  /// Erreur levée par les écritures.
  Failure? writeError;

  /// Erreur émise par les flux.
  Failure? readError;

  /// Écoutes, de la plus récente à la plus ancienne.
  List<PlayHistoryEntry> get entries {
    final sorted = List.of(_entries)
      ..sort((a, b) {
        final byDate = b.playedAt.compareTo(a.playedAt);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return sorted;
  }

  Stream<T> _watch<T>(T Function() read) async* {
    if (readError case final error?) {
      throw error;
    }
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  void _write() {
    if (writeError case final error?) {
      throw error;
    }
  }

  @override
  Future<int> record(ListenRecord listen) async {
    _write();
    final track = lookup(listen.trackId);
    if (track == null) {
      throw const DatabaseFailure('Morceau inconnu');
    }
    final id = _nextId++;
    _entries.add(
      PlayHistoryEntry(
        id: id,
        track: track,
        playedAt: listen.playedAt,
        listened: listen.listened,
        completed: listen.completed,
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> updateListen(
    int entryId, {
    required Duration listened,
    required bool completed,
  }) async {
    _write();
    final index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index < 0) {
      return;
    }
    final entry = _entries[index];
    _entries[index] = PlayHistoryEntry(
      id: entry.id,
      track: entry.track,
      playedAt: entry.playedAt,
      listened: listened,
      completed: completed,
    );
    _changes.add(null);
  }

  @override
  Stream<List<PlayHistoryEntry>> watchHistory() => _watch(() => entries);

  @override
  Future<void> deleteEntry(int entryId) async {
    _write();
    _entries.removeWhere((entry) => entry.id == entryId);
    _changes.add(null);
  }

  @override
  Future<void> restoreEntry(PlayHistoryEntry entry) async {
    _write();
    _entries.add(entry);
    _changes.add(null);
  }

  @override
  Future<void> clear() async {
    _write();
    _entries.clear();
    _changes.add(null);
  }

  @override
  Stream<List<Track>> watchRecentlyPlayed({int limit = 50}) => _watch(() {
    final seen = <int>{};
    return [
      for (final entry in entries)
        if (seen.add(entry.track.id)) entry.track,
    ].take(limit).toList();
  });

  @override
  Stream<List<PlayCount>> watchMostPlayed({int limit = 50}) => _watch(() {
    final counts = <int, PlayCount>{};
    for (final entry in entries.reversed) {
      final previous = counts[entry.track.id];
      counts[entry.track.id] = PlayCount(
        track: entry.track,
        count: (previous?.count ?? 0) + 1,
        lastPlayedAt: entry.playedAt,
      );
    }
    final sorted = counts.values.toList()
      ..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0
            ? byCount
            : b.lastPlayedAt.compareTo(a.lastPlayedAt);
      });
    return sorted.take(limit).toList();
  });
}
