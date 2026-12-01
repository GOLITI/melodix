import 'package:drift/drift.dart';
import 'package:melodix/data/database/tables/tracks.dart';

/// Journal des écoutes.
@DataClassName('PlayHistoryRow')
@TableIndex(name: 'idx_play_history_track_id', columns: {#trackId})
@TableIndex(name: 'idx_play_history_played_at', columns: {#playedAt})
class PlayHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get playedAt => dateTime()();
  IntColumn get listenedMs => integer()();
  BoolColumn get completed => boolean()();

  @override
  List<String> get customConstraints => ['CHECK (listened_ms >= 0)'];
}
