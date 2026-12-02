// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_dao.dart';

// ignore_for_file: type=lint
mixin _$SearchDaoMixin on DatabaseAccessor<AppDatabase> {
  TracksFts get tracksFts => attachedDatabase.tracksFts;
  $ArtistsTable get artists => attachedDatabase.artists;
  $AlbumsTable get albums => attachedDatabase.albums;
  $TracksTable get tracks => attachedDatabase.tracks;
  $SearchHistoryTable get searchHistory => attachedDatabase.searchHistory;
  Selectable<int> searchTrackIds(String query, int limit) {
    return customSelect(
      'SELECT tracks_fts."rowid" AS id FROM tracks_fts WHERE tracks_fts MATCH ?1 ORDER BY rank LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(limit)],
      readsFrom: {this.tracksFts},
    ).map((QueryRow row) => row.read<int>('id'));
  }

  Selectable<int> searchAlbumIds(String query, int limit) {
    return customSelect(
      'SELECT DISTINCT t.album_id AS id FROM tracks_fts INNER JOIN tracks AS t ON t.id = tracks_fts."rowid" WHERE tracks_fts MATCH ?1 AND t.is_hidden = 0 LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(limit)],
      readsFrom: {this.tracks, this.tracksFts},
    ).map((QueryRow row) => row.read<int>('id'));
  }

  Selectable<int> searchArtistIds(String query, int limit) {
    return customSelect(
      'SELECT DISTINCT t.artist_id AS id FROM tracks_fts INNER JOIN tracks AS t ON t.id = tracks_fts."rowid" WHERE tracks_fts MATCH ?1 AND t.is_hidden = 0 LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(limit)],
      readsFrom: {this.tracks, this.tracksFts},
    ).map((QueryRow row) => row.read<int>('id'));
  }

  SearchDaoManager get managers => SearchDaoManager(this);
}

class SearchDaoManager {
  final _$SearchDaoMixin _db;
  SearchDaoManager(this._db);
  $TracksFtsTableManager get tracksFts =>
      $TracksFtsTableManager(_db.attachedDatabase, _db.tracksFts);
  $$ArtistsTableTableManager get artists =>
      $$ArtistsTableTableManager(_db.attachedDatabase, _db.artists);
  $$AlbumsTableTableManager get albums =>
      $$AlbumsTableTableManager(_db.attachedDatabase, _db.albums);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db.attachedDatabase, _db.tracks);
  $$SearchHistoryTableTableManager get searchHistory =>
      $$SearchHistoryTableTableManager(_db.attachedDatabase, _db.searchHistory);
}
