import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/entities/track_metadata.dart';

/// Accès à la bibliothèque indexée.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class LibraryRepository {
  /// Morceaux triés selon [sort] et restreints par [filter].
  Stream<List<Track>> watchTracks(
    LibrarySort<TrackSortField> sort, {
    TrackFilter filter = TrackFilter.none,
  });

  /// Genres et dossiers présents, pour la feuille de filtres.
  Stream<FilterOptions> watchFilterOptions();

  Stream<List<Album>> watchAlbums(LibrarySort<AlbumSortField> sort);

  Stream<List<Artist>> watchArtists(LibrarySort<ArtistSortField> sort);

  /// Émet `null` si l'album n'existe pas (ou plus).
  Stream<Album?> watchAlbum(int albumId);

  /// Morceaux de l'album, par disque puis numéro de piste.
  Stream<List<Track>> watchAlbumTracks(int albumId);

  /// Émet `null` si l'artiste n'existe pas (ou plus).
  Stream<Artist?> watchArtist(int artistId);

  /// Albums contenant au moins un morceau de l'artiste, du plus récent au
  /// plus ancien.
  Stream<List<Album>> watchArtistAlbums(int artistId);

  /// Morceaux de l'artiste, par titre.
  Stream<List<Track>> watchArtistTracks(int artistId);

  Stream<LibrarySummary> watchSummary();

  /// Fichiers déjà indexés, par chemin.
  Future<Map<String, IndexedFile>> indexedFiles();

  /// Chemins des morceaux indexés, regroupés par clé de doublon logique
  /// (voir `logicalTrackKey`).
  Future<Map<String, List<String>>> logicalKeys();

  /// Crée ou met à jour les morceaux (clé : chemin du fichier) dans une
  /// seule transaction. Un morceau enregistré redevient disponible.
  Future<void> saveTracks(List<TrackMetadata> tracks);

  Future<void> markUnavailable(Iterable<String> filePaths);

  /// Masque ([hidden] vrai) ou réaffiche des morceaux. Un morceau masqué
  /// disparaît de toutes les listes, sans toucher au fichier, et reste
  /// masqué après un rescan.
  Future<void> setHidden(Iterable<int> trackIds, {required bool hidden});

  /// Morceaux masqués, par titre.
  Stream<List<Track>> watchHiddenTracks();

  /// Supprime les morceaux puis les albums et artistes devenus orphelins.
  /// Retourne le nombre de morceaux supprimés.
  Future<int> deleteTracks(Iterable<String> filePaths);

  /// Pochettes référencées par les albums.
  Future<Set<String>> artworkPaths();

  /// Retire les pochettes évincées du cache des albums qui les utilisent.
  Future<void> clearArtwork(Iterable<String> artworkPaths);
}
