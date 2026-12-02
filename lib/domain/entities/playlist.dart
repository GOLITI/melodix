import 'package:melodix/domain/entities/track.dart';

/// Playlist utilisateur, avec ses agrégats d'affichage.
final class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.trackCount,
    required this.totalDuration,
    required this.artworkPaths,
    required this.updatedAt,
  });

  /// Nombre maximal de pochettes de la mosaïque.
  static const int mosaicSize = 4;

  final int id;
  final String name;
  final int trackCount;
  final Duration totalDuration;

  /// Pochettes des premiers albums distincts (au plus [mosaicSize] ; `null`
  /// pour un album sans pochette).
  final List<String?> artworkPaths;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is Playlist &&
      other.id == id &&
      other.name == name &&
      other.trackCount == trackCount &&
      other.totalDuration == totalDuration &&
      _sameList(other.artworkPaths, artworkPaths) &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    trackCount,
    totalDuration,
    Object.hashAll(artworkPaths),
    updatedAt,
  );
}

/// Entrée d'une playlist : un même morceau peut y figurer plusieurs fois,
/// chaque entrée est identifiée par sa [position].
final class PlaylistEntry {
  const PlaylistEntry({required this.position, required this.track});

  final int position;
  final Track track;

  @override
  bool operator ==(Object other) =>
      other is PlaylistEntry &&
      other.position == position &&
      other.track == track;

  @override
  int get hashCode => Object.hash(position, track);
}

/// Traitement des morceaux déjà présents lors d'un ajout.
enum DuplicatePolicy {
  /// Ne rien ajouter et signaler les doublons (l'utilisateur décide).
  ask,

  /// Ajouter seulement les morceaux absents.
  skip,

  /// Tout ajouter, doublons compris.
  add,
}

/// Résultat d'un ajout de morceaux à une playlist.
sealed class AddTracksResult {
  const AddTracksResult();
}

/// [count] morceaux ajoutés.
final class TracksAdded extends AddTracksResult {
  const TracksAdded(this.count);

  final int count;
}

/// Rien n'a été ajouté : [duplicateIds] sont déjà dans la playlist et
/// l'utilisateur doit choisir (ignorer ou ajouter quand même).
final class DuplicatesFound extends AddTracksResult {
  const DuplicatesFound(this.duplicateIds, {required this.total});

  final Set<int> duplicateIds;

  /// Nombre de morceaux demandés.
  final int total;
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }
  return true;
}
