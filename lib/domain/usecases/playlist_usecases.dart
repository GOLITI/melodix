import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/repositories/playlist_repository.dart';

/// Nom de playlist nettoyé (espaces de bord retirés, espaces internes
/// réduits). Un nom vide lève une [ValidationFailure]. Deux playlists peuvent
/// porter le même nom.
String normalizePlaylistName(String name) {
  final cleaned = name.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (cleaned.isEmpty) {
    throw const ValidationFailure('Nom de playlist vide');
  }
  return cleaned;
}

/// Crée une playlist ; retourne son identifiant.
final class CreatePlaylist {
  const CreatePlaylist(this._playlists);

  final PlaylistRepository _playlists;

  Future<int> call(String name) async =>
      _playlists.create(normalizePlaylistName(name));
}

/// Renomme une playlist.
final class RenamePlaylist {
  const RenamePlaylist(this._playlists);

  final PlaylistRepository _playlists;

  Future<void> call(int playlistId, String name) async =>
      _playlists.rename(playlistId, normalizePlaylistName(name));
}

/// Ajoute des morceaux à une playlist en appliquant [DuplicatePolicy].
final class AddTracksToPlaylist {
  const AddTracksToPlaylist(this._playlists);

  final PlaylistRepository _playlists;

  Future<AddTracksResult> call(
    int playlistId,
    List<int> trackIds, {
    DuplicatePolicy policy = DuplicatePolicy.ask,
  }) async {
    if (trackIds.isEmpty) {
      return const TracksAdded(0);
    }
    final present = policy == DuplicatePolicy.add
        ? const <int>{}
        : await _playlists.presentTrackIds(playlistId, trackIds);
    if (present.isNotEmpty && policy == DuplicatePolicy.ask) {
      return DuplicatesFound(present, total: trackIds.length);
    }
    final toAdd = [
      for (final id in trackIds)
        if (!present.contains(id)) id,
    ];
    if (toAdd.isNotEmpty) {
      await _playlists.addTracks(playlistId, toAdd);
    }
    return TracksAdded(toAdd.length);
  }
}

/// Déplace l'entrée d'indice [from] à l'indice final [to] et enregistre le
/// nouvel ordre.
final class ReorderPlaylist {
  const ReorderPlaylist(this._playlists);

  final PlaylistRepository _playlists;

  /// Liste réordonnée, sans toucher à la base (affichage immédiat).
  static List<T> moved<T>(List<T> items, int from, int to) {
    RangeError.checkValidIndex(from, items, 'from');
    RangeError.checkValidIndex(to, items, 'to');
    final result = List.of(items);
    final item = result.removeAt(from);
    result.insert(to, item);
    return result;
  }

  Future<void> call(
    int playlistId,
    List<PlaylistEntry> entries,
    int from,
    int to,
  ) async {
    if (from == to) {
      return;
    }
    await _playlists.reorder(playlistId, [
      for (final entry in moved(entries, from, to)) entry.position,
    ]);
  }
}
