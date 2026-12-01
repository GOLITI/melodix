/// Morceau de la bibliothèque, tel qu'affiché par l'interface.
///
/// [artistName] et [albumTitle] valent une chaîne vide quand la balise
/// manquait : l'interface affiche alors « Artiste inconnu » ou
/// « Album inconnu » dans la langue de l'utilisateur.
final class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.albumId,
    required this.albumTitle,
    required this.duration,
    required this.format,
    required this.filePath,
    required this.fileSize,
    required this.dateAdded,
    required this.dateModified,
    required this.isAvailable,
    this.trackNumber,
    this.discNumber,
    this.year,
    this.genre,
    this.bitrateKbps,
    this.artworkPath,
  });

  final int id;
  final String title;
  final int artistId;
  final String artistName;
  final int albumId;
  final String albumTitle;
  final Duration duration;
  final int? trackNumber;
  final int? discNumber;
  final int? year;
  final String? genre;
  final int? bitrateKbps;

  /// Format du fichier en majuscules (« MP3 », « FLAC »…).
  final String format;
  final String filePath;

  /// Taille du fichier en octets.
  final int fileSize;
  final DateTime dateAdded;
  final DateTime dateModified;

  /// Faux quand le fichier n'a pas été retrouvé lors du dernier scan.
  final bool isAvailable;

  /// Pochette de l'album dans le cache disque, si elle existe.
  final String? artworkPath;

  @override
  bool operator ==(Object other) =>
      other is Track &&
      other.id == id &&
      other.title == title &&
      other.artistId == artistId &&
      other.artistName == artistName &&
      other.albumId == albumId &&
      other.albumTitle == albumTitle &&
      other.duration == duration &&
      other.trackNumber == trackNumber &&
      other.discNumber == discNumber &&
      other.year == year &&
      other.genre == genre &&
      other.bitrateKbps == bitrateKbps &&
      other.format == format &&
      other.filePath == filePath &&
      other.fileSize == fileSize &&
      other.dateAdded == dateAdded &&
      other.dateModified == dateModified &&
      other.isAvailable == isAvailable &&
      other.artworkPath == artworkPath;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artistId,
    albumId,
    duration,
    filePath,
    fileSize,
    dateModified,
    isAvailable,
    artworkPath,
  );
}
