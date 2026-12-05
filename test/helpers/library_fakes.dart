import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:melodix/domain/services/artwork_cache.dart';
import 'package:melodix/domain/services/audio_scanner_service.dart';
import 'package:melodix/domain/services/metadata_extractor.dart';
import 'package:melodix/domain/services/permission_service.dart';

final DateTime testDate = DateTime(2026, 1, 1, 12);

AudioFileStamp stamp(String path, {int size = 1000, DateTime? modified}) =>
    AudioFileStamp(path: path, size: size, modified: modified ?? testDate);

TrackMetadata buildMetadata(
  String path, {
  String title = 'Titre',
  String artist = 'Artiste',
  String album = 'Album',
  String? albumArtist,
  Duration duration = const Duration(minutes: 3),
  int? trackNumber,
  int? discNumber,
  int? year,
  String? genre,
  int fileSize = 1000,
  DateTime? modified,
  String? artworkPath,
}) => TrackMetadata(
  filePath: path,
  title: title,
  artistName: artist,
  albumTitle: album,
  albumArtistName: albumArtist ?? artist,
  duration: duration,
  trackNumber: trackNumber,
  discNumber: discNumber,
  year: year,
  genre: genre,
  bitrateKbps: 320,
  format: 'MP3',
  fileSize: fileSize,
  dateModified: modified ?? testDate,
  artworkPath: artworkPath,
);

Track buildTrack({
  int id = 1,
  String title = 'Titre',
  int artistId = 1,
  String artistName = 'Artiste',
  int albumId = 1,
  String albumTitle = 'Album',
  Duration duration = const Duration(minutes: 3, seconds: 7),
  int? trackNumber,
  int? discNumber,
  String? genre,
  int? year = 2013,
  bool isAvailable = true,
  String? path,
}) => Track(
  id: id,
  title: title,
  artistId: artistId,
  artistName: artistName,
  albumId: albumId,
  albumTitle: albumTitle,
  duration: duration,
  trackNumber: trackNumber,
  discNumber: discNumber,
  genre: genre,
  year: year,
  bitrateKbps: 320,
  format: 'MP3',
  filePath: path ?? '/storage/emulated/0/Music/$id.mp3',
  fileSize: 4 * 1024 * 1024,
  dateAdded: testDate,
  dateModified: testDate,
  isAvailable: isAvailable,
);

Album buildAlbum({
  int id = 1,
  String title = 'Album',
  int artistId = 1,
  String artistName = 'Artiste',
  int trackCount = 1,
  int? year = 2013,
}) => Album(
  id: id,
  title: title,
  artistId: artistId,
  artistName: artistName,
  year: year,
  trackCount: trackCount,
  totalDuration: Duration(minutes: 3 * trackCount),
);

Artist buildArtist({
  int id = 1,
  String name = 'Artiste',
  int albumCount = 1,
  int trackCount = 1,
}) =>
    Artist(id: id, name: name, albumCount: albumCount, trackCount: trackCount);

/// Scanner simulé : renvoie [files], ou attend [pending] s'il est défini.
final class FakeAudioScanner implements AudioScannerService {
  FakeAudioScanner([List<AudioFileStamp>? files]) : files = [...?files];

  List<AudioFileStamp> files;
  Failure? error;
  Completer<void>? pending;
  int calls = 0;

  @override
  Future<List<AudioFileStamp>> listAudioFiles() async {
    calls++;
    await pending?.future;
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return List.of(files);
  }
}

/// Extracteur simulé : métadonnées de [byPath], sinon générées depuis le
/// chemin ; les chemins de [failing] échouent.
final class FakeMetadataExtractor implements MetadataExtractor {
  final Map<String, TrackMetadata> byPath = {};
  final Set<String> failing = {};
  final List<List<AudioFileStamp>> requests = [];

  int get extractedCount =>
      requests.fold(0, (count, request) => count + request.length);

  @override
  Future<List<ExtractionResult>> extract(List<AudioFileStamp> files) async {
    requests.add(files);
    return [
      for (final file in files)
        if (failing.contains(file.path))
          ExtractionFailed(file.path)
        else
          ExtractionSucceeded(
            byPath[file.path] ??
                buildMetadata(
                  file.path,
                  title: file.path.split('/').last,
                  fileSize: file.size,
                  modified: file.modified,
                ),
          ),
    ];
  }
}

/// Cache simulé : évince les chemins de [evict] parmi ceux référencés.
final class FakeArtworkCache implements ArtworkCache {
  final Set<String> evict = {};
  Set<String>? lastReferenced;

  /// Erreur imprévue (hors Failure) levée par [prune].
  Error? unexpectedError;

  @override
  Future<Set<String>> prune(Set<String> referenced) async {
    final error = unexpectedError;
    if (error != null) {
      throw error;
    }
    lastReferenced = referenced;
    return evict.intersection(referenced);
  }
}

final class FakePermissionService implements PermissionService {
  FakePermissionService({
    this.status = AudioPermissionStatus.granted,
    AudioPermissionStatus? requestResult,
  }) : requestResult = requestResult ?? status;

  AudioPermissionStatus status;
  AudioPermissionStatus requestResult;
  Failure? statusError;
  Failure? settingsError;
  int requestCalls = 0;
  int settingsCalls = 0;
  int notificationRequests = 0;
  Failure? notificationError;

  @override
  Future<AudioPermissionStatus> audioStatus() async {
    final failure = statusError;
    if (failure != null) {
      throw failure;
    }
    return status;
  }

  @override
  Future<AudioPermissionStatus> requestAudio() async {
    requestCalls++;
    status = requestResult;
    return status;
  }

  @override
  Future<void> requestNotifications() async {
    notificationRequests++;
    final failure = notificationError;
    if (failure != null) {
      throw failure;
    }
  }

  @override
  Future<bool> openSettings() async {
    settingsCalls++;
    final failure = settingsError;
    if (failure != null) {
      throw failure;
    }
    return true;
  }
}

/// [LibraryRepository] en mémoire pour les tests de widgets : renvoie des
/// listes fixées (le tri est celui des listes fournies).
final class FakeLibraryRepository implements LibraryRepository {
  FakeLibraryRepository({
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
  });

  List<Track> tracks;
  List<Album> albums;
  List<Artist> artists;

  /// Erreur émise par tous les flux.
  Failure? error;

  /// Flux des morceaux qui n'émet jamais (état de chargement).
  bool neverEmitTracks = false;

  final List<LibrarySort<TrackSortField>> requestedTrackSorts = [];
  final List<TrackMetadata> saved = [];

  Stream<T> _emit<T>(T value) {
    final failure = error;
    return failure != null ? Stream.error(failure) : Stream.value(value);
  }

  /// Filtres demandés, dans l'ordre.
  final List<TrackFilter> requestedFilters = [];

  @override
  Stream<List<Track>> watchTracks(
    LibrarySort<TrackSortField> sort, {
    TrackFilter filter = TrackFilter.none,
  }) {
    requestedTrackSorts.add(sort);
    requestedFilters.add(filter);
    return neverEmitTracks
        ? const Stream.empty()
        : _emit(tracks.where((track) => matchesFilter(track, filter)).toList());
  }

  @override
  Stream<FilterOptions> watchFilterOptions() {
    return _emit(
      FilterOptions(
        genres: {for (final track in tracks) ?track.genre}.toList()..sort(),
        folders: {
          for (final track in tracks)
            track.filePath.substring(0, track.filePath.lastIndexOf('/')),
        }.toList()..sort(),
      ),
    );
  }

  @override
  Stream<List<Album>> watchAlbums(LibrarySort<AlbumSortField> sort) =>
      _emit(albums);

  @override
  Stream<List<Artist>> watchArtists(LibrarySort<ArtistSortField> sort) =>
      _emit(artists);

  @override
  Stream<Album?> watchAlbum(int albumId) =>
      _emit(albums.where((album) => album.id == albumId).firstOrNull);

  @override
  Stream<List<Track>> watchAlbumTracks(int albumId) =>
      _emit(tracks.where((track) => track.albumId == albumId).toList());

  @override
  Stream<Artist?> watchArtist(int artistId) =>
      _emit(artists.where((artist) => artist.id == artistId).firstOrNull);

  @override
  Stream<List<Album>> watchArtistAlbums(int artistId) {
    final albumIds = {
      for (final track in tracks)
        if (track.artistId == artistId) track.albumId,
    };
    return _emit(albums.where((album) => albumIds.contains(album.id)).toList());
  }

  @override
  Stream<List<Track>> watchArtistTracks(int artistId) =>
      _emit(tracks.where((track) => track.artistId == artistId).toList());

  @override
  Stream<LibrarySummary> watchSummary() => _emit(
    LibrarySummary(
      trackCount: tracks.length,
      unavailableCount: tracks.where((track) => !track.isAvailable).length,
    ),
  );

  @override
  Future<Map<String, IndexedFile>> indexedFiles() async => {};

  @override
  Future<Map<String, List<String>>> logicalKeys() async => {};

  @override
  Future<void> saveTracks(List<TrackMetadata> tracks) async =>
      saved.addAll(tracks);

  final List<String> markedUnavailable = [];

  /// Erreur levée par [markUnavailable].
  Failure? unavailableError;

  @override
  Future<void> markUnavailable(Iterable<String> filePaths) async {
    final failure = unavailableError;
    if (failure != null) {
      throw failure;
    }
    markedUnavailable.addAll(filePaths);
  }

  /// Morceaux masqués.
  final Set<int> hiddenIds = {};

  /// Erreur levée par [setHidden].
  Failure? hideError;

  @override
  Future<void> setHidden(Iterable<int> trackIds, {required bool hidden}) async {
    if (hideError case final failure?) {
      throw failure;
    }
    hidden ? hiddenIds.addAll(trackIds) : hiddenIds.removeAll(trackIds);
    _hiddenChanges.add(null);
  }

  final StreamController<void> _hiddenChanges = StreamController.broadcast();

  List<Track> get _hidden => [
    for (final track in tracks)
      if (hiddenIds.contains(track.id)) track,
  ];

  @override
  Stream<List<Track>> watchHiddenTracks() async* {
    if (error case final failure?) {
      throw failure;
    }
    yield _hidden;
    await for (final _ in _hiddenChanges.stream) {
      yield _hidden;
    }
  }

  /// Chemins supprimés de la base.
  final List<String> deletedPaths = [];

  @override
  Future<int> deleteTracks(Iterable<String> filePaths) async {
    deletedPaths.addAll(filePaths);
    return filePaths.length;
  }

  @override
  Future<Set<String>> artworkPaths() async => {};

  @override
  Future<void> clearArtwork(Iterable<String> artworkPaths) async {}
}

/// Filtre appliqué en mémoire par les faux repositories (les favoris ne sont
/// pas connus ici).
bool matchesFilter(Track track, TrackFilter filter) {
  final duration = track.duration;
  return (filter.genres.isEmpty || filter.genres.contains(track.genre)) &&
      switch (filter.duration) {
        DurationRange.any => true,
        DurationRange.short => duration < DurationRange.shortLimit,
        DurationRange.medium =>
          duration >= DurationRange.shortLimit &&
              duration <= DurationRange.longLimit,
        DurationRange.long => duration > DurationRange.longLimit,
      } &&
      (filter.folders.isEmpty ||
          filter.folders.any(
            (folder) => track.filePath.startsWith('$folder/'),
          ));
}
