import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/queue_items.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/track.dart';

part 'playback_dao.g.dart';

/// File de lecture persistée (`queue_items`).
@DriftAccessor(tables: [QueueItems, Tracks, Artists, Albums])
class PlaybackDao extends DatabaseAccessor<AppDatabase>
    with _$PlaybackDaoMixin {
  PlaybackDao(super.attachedDatabase);

  /// File dans l'ordre de lecture, avec le rang d'origine de chaque morceau.
  /// Les morceaux supprimés de la bibliothèque ont disparu (cascade).
  Future<List<(Track, int)>> loadQueue() async {
    final rows = await (select(queueItems).join([
      innerJoin(tracks, tracks.id.equalsExp(queueItems.trackId)),
      innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
      innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
    ])..orderBy([OrderingTerm.asc(queueItems.position)])).get();
    return [
      for (final row in rows)
        (
          LibraryMappers.track(
            row.readTable(tracks),
            row.readTable(artists),
            row.readTable(albums),
          ),
          row.readTable(queueItems).originalPosition,
        ),
    ];
  }

  /// Remplace la file enregistrée, dans une transaction.
  Future<void> replaceQueue(List<int> trackIds, List<int> originalPositions) =>
      transaction(() async {
        await delete(queueItems).go();
        await batch(
          (batch) => batch.insertAll(queueItems, [
            for (var index = 0; index < trackIds.length; index++)
              QueueItemsCompanion.insert(
                position: Value(index),
                trackId: trackIds[index],
                originalPosition: originalPositions[index],
              ),
          ]),
        );
      });
}
