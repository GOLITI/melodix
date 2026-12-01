import 'package:drift/drift.dart';

import 'package:melodix/data/database/tables/tracks.dart';

/// File d'attente persistée. `original_position` permet de restaurer l'ordre
/// après désactivation du mode aléatoire.
@DataClassName('QueueItemRow')
@TableIndex(name: 'idx_queue_items_track_id', columns: {#trackId})
class QueueItems extends Table {
  IntColumn get position => integer()();
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  IntColumn get originalPosition => integer().unique()();

  @override
  Set<Column<Object>> get primaryKey => {position};
}
