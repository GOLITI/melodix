import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/play_history.dart';

import '../../helpers/library_fakes.dart';

void main() {
  PlayHistoryEntry entry(int id, DateTime at) => PlayHistoryEntry(
    id: id,
    track: buildTrack(id: id),
    playedAt: at,
    listened: const Duration(seconds: 30),
    completed: false,
  );

  test('regroupement par jour local, ordre conservé', () {
    final days = groupByDay([
      entry(4, DateTime(2026, 12, 3, 23, 59)),
      entry(3, DateTime(2026, 12, 3, 0, 1)),
      entry(2, DateTime(2026, 12, 2, 12)),
      entry(1, DateTime(2025, 1, 1, 8)),
    ]);

    expect(days.map((day) => day.day), [
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 2),
      DateTime(2025),
    ]);
    expect(days.first.entries.map((e) => e.id), [4, 3]);
    expect(days.last.entries.single.id, 1);
  });

  test('aucune écoute : aucun jour', () {
    expect(groupByDay(const []), isEmpty);
  });
}
