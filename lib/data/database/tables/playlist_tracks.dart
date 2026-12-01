import 'package:drift/drift.dart';
import 'package:melodix/data/database/tables/playlists.dart';
import 'package:melodix/data/database/tables/tracks.dart';

/// Contenu ordonné des playlists. Clé primaire sur (playlist, position) ;
/// supprimer une playlist ou un morceau supprime ses entrées.
@DataClassName('PlaylistTrackRow')
@TableIndex(name: 'idx_playlist_tracks_track_id', columns: {#trackId})
class PlaylistTracks extends Table {
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {playlistId, position};

  @override
  List<String> get customConstraints => ['CHECK (position >= 0)'];
}
