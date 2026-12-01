import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/track.dart';

/// Conversions des lignes drift vers les entités du domaine.
abstract final class LibraryMappers {
  static Track track(TrackRow track, ArtistRow artist, AlbumRow album) => Track(
    id: track.id,
    title: track.title,
    artistId: artist.id,
    artistName: artist.name,
    albumId: album.id,
    albumTitle: album.title,
    duration: Duration(milliseconds: track.durationMs),
    trackNumber: track.trackNumber,
    discNumber: track.discNumber,
    year: track.year,
    genre: track.genre,
    bitrateKbps: track.bitrate,
    format: track.format,
    filePath: track.filePath,
    fileSize: track.fileSize,
    dateAdded: track.dateAdded,
    dateModified: track.dateModified,
    isAvailable: track.isAvailable,
    artworkPath: album.artworkPath,
  );

  static Album album(
    AlbumRow album,
    ArtistRow artist, {
    required int trackCount,
    required int totalDurationMs,
  }) => Album(
    id: album.id,
    title: album.title,
    artistId: artist.id,
    artistName: artist.name,
    year: album.year,
    artworkPath: album.artworkPath,
    trackCount: trackCount,
    totalDuration: Duration(milliseconds: totalDurationMs),
  );

  static Artist artist(
    ArtistRow artist, {
    required int albumCount,
    required int trackCount,
    required String? artworkPath,
  }) => Artist(
    id: artist.id,
    name: artist.name,
    albumCount: albumCount,
    trackCount: trackCount,
    artworkPath: artworkPath,
  );
}
