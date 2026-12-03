import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:melodix/data/database/daos/favorites_dao.dart';
import 'package:melodix/data/database/daos/history_dao.dart';
import 'package:melodix/data/database/daos/library_dao.dart';
import 'package:melodix/data/database/daos/playback_dao.dart';
import 'package:melodix/data/database/daos/playlist_dao.dart';
import 'package:melodix/data/database/daos/search_dao.dart';
import 'package:melodix/data/database/daos/settings_dao.dart';
import 'package:melodix/data/database/daos/stats_dao.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/favorites.dart';
import 'package:melodix/data/database/tables/play_history.dart';
import 'package:melodix/data/database/tables/playlist_tracks.dart';
import 'package:melodix/data/database/tables/playlists.dart';
import 'package:melodix/data/database/tables/queue_items.dart';
import 'package:melodix/data/database/tables/search_history.dart';
import 'package:melodix/data/database/tables/settings.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// Base SQLite de Melodix (schéma complet de la version 1).
///
/// Toute modification de schéma incrémente [schemaVersion], fournit une étape
/// de migration et un nouveau dump via `dart run drift_dev make-migrations`.
@DriftDatabase(
  tables: [
    Artists,
    Albums,
    Tracks,
    Playlists,
    PlaylistTracks,
    Favorites,
    PlayHistory,
    QueueItems,
    SearchHistory,
    Settings,
  ],
  daos: [
    FavoritesDao,
    HistoryDao,
    LibraryDao,
    PlaybackDao,
    PlaylistDao,
    SearchDao,
    SettingsDao,
    StatsDao,
  ],
  include: {'tables/tracks_fts.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Base persistée sur l'appareil.
  AppDatabase.onDevice() : super(driftDatabase(name: 'melodix'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Base de données unique de l'application. Remplacée par une base en mémoire
/// dans les tests.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase.onDevice();
  ref.onDispose(database.close);
  return database;
}
