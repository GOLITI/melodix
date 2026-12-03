import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/domain/repositories/stats_repository.dart';

/// Statistiques simulées : résultats fournis par le test, réémis à chaque
/// [notify] (nouvelle écoute).
final class FakeStatsRepository implements StatsRepository {
  FakeStatsRepository({
    this.firstListen,
    ListeningSummary Function(StatsWindow window)? summary,
    List<TopItem> Function(TopCategory category, TopMetric metric)? top,
  }) : summary = summary ?? _empty,
       top = top ?? ((_, _) => const []);

  DateTime? firstListen;
  ListeningSummary Function(StatsWindow window) summary;
  List<TopItem> Function(TopCategory category, TopMetric metric) top;

  /// Fenêtres demandées, dans l'ordre.
  final List<StatsWindow> windows = [];

  /// Erreur émise par les flux.
  Failure? readError;

  final StreamController<void> _changes = StreamController.broadcast();

  /// Simule une nouvelle écoute : les flux réémettent.
  void notify() => _changes.add(null);

  static ListeningSummary _empty(StatsWindow window) =>
      ListeningSummary.fromBuckets(
        window,
        listened: Duration.zero,
        plays: 0,
        listenedByBucket: const {},
      );

  Stream<T> _watch<T>(T Function() read) async* {
    if (readError case final error?) {
      throw error;
    }
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<DateTime?> watchFirstListen() => _watch(() => firstListen);

  @override
  Stream<ListeningSummary> watchSummary(StatsWindow window) {
    windows.add(window);
    return _watch(() => summary(window));
  }

  @override
  Stream<List<TopItem>> watchTop(
    TopCategory category,
    StatsRange range, {
    TopMetric metric = TopMetric.plays,
    int limit = 10,
  }) => _watch(() => top(category, metric));
}
