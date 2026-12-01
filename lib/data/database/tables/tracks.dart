import 'package:drift/drift.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';

/// Morceaux indexés. `file_path` est unique : un fichier n'est jamais indexé
/// deux fois. `is_available` passe à faux quand le fichier disparaît.
@DataClassName('TrackRow')
@TableIndex(name: 'idx_tracks_title_normalized', columns: {#titleNormalized})
@TableIndex(name: 'idx_tracks_album_id', columns: {#albumId})
@TableIndex(name: 'idx_tracks_artist_id', columns: {#artistId})
@TableIndex(name: 'idx_tracks_date_added', columns: {#dateAdded})
class Tracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get titleNormalized => text()();
  IntColumn get artistId =>
      integer().references(Artists, #id, onDelete: KeyAction.restrict)();
  IntColumn get albumId =>
      integer().references(Albums, #id, onDelete: KeyAction.restrict)();
  IntColumn get durationMs => integer()();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get discNumber => integer().nullable()();
  IntColumn get year => integer().nullable()();
  TextColumn get genre => text().nullable()();
  IntColumn get bitrate => integer().nullable()();
  TextColumn get format => text()();
  TextColumn get filePath => text().unique()();
  IntColumn get fileSize => integer()();
  DateTimeColumn get dateAdded => dateTime()();
  DateTimeColumn get dateModified => dateTime()();
  BoolColumn get isAvailable => boolean().withDefault(const Constant(true))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    'CHECK (duration_ms >= 0)',
    'CHECK (file_size >= 0)',
  ];
}
