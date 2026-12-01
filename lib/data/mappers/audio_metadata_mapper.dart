import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:path/path.dart' as p;

/// Convertit les balises lues dans un fichier en [TrackMetadata] assainies.
///
/// Les balises proviennent de fichiers non maîtrisés : les textes sont
/// débarrassés des caractères de contrôle et tronqués, les nombres hors
/// bornes sont ignorés. Une balise absente reçoit une valeur de repli
/// (nom du fichier pour le titre, chaîne vide pour l'artiste et l'album).
abstract final class AudioMetadataMapper {
  /// Longueur maximale d'un texte issu d'une balise.
  static const int maxTextLength = 256;

  static TrackMetadata map(
    AudioMetadata metadata,
    AudioFileStamp file, {
    String? artworkPath,
  }) {
    final artist =
        cleanText(metadata.artist) ??
        metadata.performers.map(cleanText).nonNulls.firstOrNull ??
        '';
    final duration = metadata.duration ?? Duration.zero;
    return TrackMetadata(
      filePath: file.path,
      title: cleanText(metadata.title) ?? fileTitle(file.path),
      artistName: artist,
      albumTitle: cleanText(metadata.album) ?? '',
      albumArtistName: cleanText(metadata.albumArtist) ?? artist,
      duration: duration.isNegative ? Duration.zero : duration,
      trackNumber: _positive(metadata.trackNumber, max: 999),
      discNumber: _positive(metadata.discNumber, max: 99),
      year: _positive(metadata.year?.year, max: 9999),
      genre: metadata.genres.map(cleanText).nonNulls.firstOrNull,
      bitrateKbps: bitrateInKbps(metadata.bitrate),
      format: formatOf(file.path),
      fileSize: file.size,
      dateModified: file.modified,
      artworkPath: artworkPath,
    );
  }

  /// Texte assaini, ou `null` s'il est vide.
  static String? cleanText(String? value) {
    if (value == null) {
      return null;
    }
    final cleaned = value
        .replaceAll(_controlCharacters, ' ')
        .replaceAll(_whitespace, ' ')
        .trim();
    if (cleaned.isEmpty) {
      return null;
    }
    return cleaned.length > maxTextLength
        ? cleaned.substring(0, maxTextLength).trimRight()
        : cleaned;
  }

  /// Titre de repli : le nom du fichier sans son extension.
  static String fileTitle(String path) =>
      cleanText(p.basenameWithoutExtension(path)) ??
      cleanText(p.basename(path)) ??
      path;

  /// Extension en majuscules, sans le point (`MP3`, `FLAC`…).
  static String formatOf(String path) {
    final extension = p.extension(path);
    return extension.length > 1
        ? extension.substring(1).toUpperCase()
        : 'AUDIO';
  }

  /// Les lecteurs de balises renvoient le débit en bit/s ou en kbit/s selon
  /// le format : toute valeur supérieure à 10 000 est considérée en bit/s.
  static int? bitrateInKbps(int? bitrate) {
    if (bitrate == null || bitrate <= 0) {
      return null;
    }
    return bitrate > 10000 ? (bitrate / 1000).round() : bitrate;
  }

  static int? _positive(int? value, {required int max}) =>
      value != null && value > 0 && value <= max ? value : null;

  static final RegExp _controlCharacters = RegExp(
    r'[\u0000-\u001F\u007F-\u009F]',
  );
  static final RegExp _whitespace = RegExp(r'\s+');
}
