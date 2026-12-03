import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/favorites_repository.dart';

/// Favoris en mémoire, à flux réactifs comme la base.
final class FakeFavoritesRepository implements FavoritesRepository {
  FakeFavoritesRepository({List<Track> tracks = const []})
    : _favorites = List.of(tracks);

  /// Du plus récent au plus ancien.
  final List<Track> _favorites;

  /// Retrouve un morceau ajouté par son identifiant.
  Track? Function(int trackId) lookup = (_) => null;

  final StreamController<void> _changes = StreamController.broadcast();

  /// Erreur levée par la prochaine écriture.
  Failure? writeError;

  /// Erreur émise par les flux.
  Failure? readError;

  List<int> get ids => [for (final track in _favorites) track.id];

  Stream<T> _watch<T>(T Function() read) async* {
    if (readError case final error?) {
      throw error;
    }
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<Set<int>> watchFavoriteIds() => _watch(() => ids.toSet());

  @override
  Stream<List<Track>> watchFavorites() => _watch(() => List.of(_favorites));

  @override
  Future<void> setFavorite(int trackId, {required bool isFavorite}) async {
    if (writeError case final error?) {
      throw error;
    }
    final present = ids.contains(trackId);
    if (isFavorite && !present) {
      final track = lookup(trackId);
      if (track != null) {
        _favorites.insert(0, track);
      }
    } else if (!isFavorite && present) {
      _favorites.removeWhere((track) => track.id == trackId);
    } else {
      return;
    }
    _changes.add(null);
  }

  @override
  Future<void> setFavorites(
    Iterable<int> trackIds, {
    required bool isFavorite,
  }) async {
    if (writeError case final error?) {
      throw error;
    }
    for (final trackId in trackIds) {
      final present = ids.contains(trackId);
      if (isFavorite && !present) {
        if (lookup(trackId) case final track?) {
          _favorites.insert(0, track);
        }
      } else if (!isFavorite && present) {
        _favorites.removeWhere((track) => track.id == trackId);
      }
    }
    _changes.add(null);
  }
}
