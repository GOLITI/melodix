import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/track.dart';

/// Résultats d'une recherche, regroupés par type.
final class SearchResults {
  const SearchResults({
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
  });

  static const SearchResults empty = SearchResults();

  /// Morceaux, du plus pertinent au moins pertinent.
  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;

  int get total => tracks.length + albums.length + artists.length;

  bool get isEmpty => total == 0;
}

/// Catégorie de résultats affichée.
enum SearchCategory { all, tracks, albums, artists }
