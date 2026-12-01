/// Métadonnées d'un fichier audio, prêtes à être enregistrées.
///
/// Les valeurs sont déjà assainies et complétées : [title] n'est jamais
/// vide (nom du fichier à défaut) ; [artistName], [albumTitle] et
/// [albumArtistName] valent une chaîne vide quand la balise manquait.
final class TrackMetadata {
  const TrackMetadata({
    required this.filePath,
    required this.title,
    required this.artistName,
    required this.albumTitle,
    required this.albumArtistName,
    required this.duration,
    required this.format,
    required this.fileSize,
    required this.dateModified,
    this.trackNumber,
    this.discNumber,
    this.year,
    this.genre,
    this.bitrateKbps,
    this.artworkPath,
  });

  final String filePath;
  final String title;
  final String artistName;
  final String albumTitle;
  final String albumArtistName;
  final Duration duration;
  final int? trackNumber;
  final int? discNumber;
  final int? year;
  final String? genre;
  final int? bitrateKbps;
  final String format;
  final int fileSize;
  final DateTime dateModified;
  final String? artworkPath;

  @override
  bool operator ==(Object other) =>
      other is TrackMetadata &&
      other.filePath == filePath &&
      other.title == title &&
      other.artistName == artistName &&
      other.albumTitle == albumTitle &&
      other.albumArtistName == albumArtistName &&
      other.duration == duration &&
      other.trackNumber == trackNumber &&
      other.discNumber == discNumber &&
      other.year == year &&
      other.genre == genre &&
      other.bitrateKbps == bitrateKbps &&
      other.format == format &&
      other.fileSize == fileSize &&
      other.dateModified == dateModified &&
      other.artworkPath == artworkPath;

  @override
  int get hashCode => Object.hash(
    filePath,
    title,
    artistName,
    albumTitle,
    albumArtistName,
    duration,
    trackNumber,
    discNumber,
    year,
    genre,
    bitrateKbps,
    format,
    fileSize,
    dateModified,
    artworkPath,
  );
}

/// Résultat de la lecture des métadonnées d'un fichier.
sealed class ExtractionResult {
  const ExtractionResult(this.path);

  final String path;
}

final class ExtractionSucceeded extends ExtractionResult {
  ExtractionSucceeded(this.metadata) : super(metadata.filePath);

  final TrackMetadata metadata;
}

/// Fichier illisible ou au format non reconnu : il est ignoré et compté
/// dans le rapport de scan.
final class ExtractionFailed extends ExtractionResult {
  const ExtractionFailed(super.path);
}
