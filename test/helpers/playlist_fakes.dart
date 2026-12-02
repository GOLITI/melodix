import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/playlist_repository.dart';

/// Playlist en mémoire du faux repository.
final class FakePlaylist {
  FakePlaylist(this.id, this.name, [List<Track> tracks = const []])
    : entries = [
        for (final (index, track) in tracks.indexed)
          PlaylistEntry(position: index, track: track),
      ];

  final int id;
  String name;
  List<PlaylistEntry> entries;
}

/// Playlists en mémoire, à flux réactifs comme la base.
final class FakePlaylistRepository implements PlaylistRepository {
  FakePlaylistRepository({
    List<FakePlaylist> playlists = const [],
    this.recent = const [],
  }) : _playlists = List.of(playlists);

  final List<FakePlaylist> _playlists;
  final List<Track> recent;
  final StreamController<void> _changes = StreamController.broadcast();

  /// Retrouve un morceau ajouté par son identifiant.
  Track? Function(int trackId) lookup = (_) => null;

  /// Erreur levée par la prochaine écriture.
  Failure? writeError;

  /// Erreur émise par les flux.
  Failure? readError;

  List<FakePlaylist> get playlists => List.unmodifiable(_playlists);

  FakePlaylist byName(String name) =>
      _playlists.firstWhere((playlist) => playlist.name == name);

  /// Titres d'une playlist, dans l'ordre.
  List<String> titlesOf(String name) => [
    for (final entry in byName(name).entries) entry.track.title,
  ];

  Stream<T> _watch<T>(T Function() read) async* {
    if (readError case final error?) {
      throw error;
    }
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  FakePlaylist? _find(int id) =>
      _playlists.where((playlist) => playlist.id == id).firstOrNull;

  Playlist _toPlaylist(FakePlaylist playlist) {
    final albums = <int>{};
    return Playlist(
      id: playlist.id,
      name: playlist.name,
      trackCount: playlist.entries.length,
      totalDuration: playlist.entries.fold(
        Duration.zero,
        (sum, entry) => sum + entry.track.duration,
      ),
      artworkPaths: [
        for (final entry in playlist.entries)
          if (albums.add(entry.track.albumId)) entry.track.artworkPath,
      ].take(Playlist.mosaicSize).toList(),
      updatedAt: DateTime(2026, 12, 2),
    );
  }

  void _write(void Function() change) {
    if (writeError case final error?) {
      throw error;
    }
    change();
    _changes.add(null);
  }

  @override
  Stream<List<Playlist>> watchPlaylists() => _watch(
    () => [
      for (final playlist in List.of(
        _playlists,
      )..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())))
        _toPlaylist(playlist),
    ],
  );

  @override
  Stream<Playlist?> watchPlaylist(int playlistId) => _watch(() {
    final playlist = _find(playlistId);
    return playlist == null ? null : _toPlaylist(playlist);
  });

  @override
  Stream<List<PlaylistEntry>> watchEntries(int playlistId) =>
      _watch(() => List.of(_find(playlistId)?.entries ?? const []));

  @override
  Stream<List<Track>> watchRecentlyAdded({int limit = 50}) =>
      _watch(() => recent.take(limit).toList());

  @override
  Future<int> create(String name) async {
    final id =
        _playlists.fold(
          0,
          (max, playlist) => playlist.id > max ? playlist.id : max,
        ) +
        1;
    _write(() => _playlists.add(FakePlaylist(id, name)));
    return id;
  }

  @override
  Future<void> rename(int playlistId, String name) async =>
      _write(() => _find(playlistId)!.name = name);

  @override
  Future<void> delete(int playlistId) async =>
      _write(() => _playlists.removeWhere((p) => p.id == playlistId));

  @override
  Future<Set<int>> presentTrackIds(
    int playlistId,
    Iterable<int> trackIds,
  ) async {
    final present = {
      for (final entry in _find(playlistId)!.entries) entry.track.id,
    };
    return trackIds.where(present.contains).toSet();
  }

  @override
  Future<void> addTracks(int playlistId, List<int> trackIds) async =>
      _write(() {
        final playlist = _find(playlistId)!;
        var next =
            playlist.entries.fold(
              -1,
              (max, entry) => entry.position > max ? entry.position : max,
            ) +
            1;
        playlist.entries = [
          ...playlist.entries,
          for (final id in trackIds)
            if (lookup(id) case final track?)
              PlaylistEntry(position: next++, track: track),
        ];
      });

  @override
  Future<void> removeEntry(int playlistId, int position) async => _write(
    () =>
        _find(playlistId)!.entries
            .removeWhere((entry) => entry.position == position),
  );

  @override
  Future<void> reorder(int playlistId, List<int> positions) async => _write(() {
    final playlist = _find(playlistId)!;
    final byPosition = {
      for (final entry in playlist.entries) entry.position: entry,
    };
    playlist.entries = [
      for (final (index, position) in positions.indexed)
        PlaylistEntry(position: index, track: byPosition[position]!.track),
    ];
  });
}
