import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/track_metadata.dart';

/// Lit les métadonnées (et la pochette) des fichiers audio.
///
/// Un fichier illisible produit un [ExtractionFailed] : il n'interrompt pas
/// le traitement des autres fichiers.
abstract interface class MetadataExtractor {
  Future<List<ExtractionResult>> extract(List<AudioFileStamp> files);
}
