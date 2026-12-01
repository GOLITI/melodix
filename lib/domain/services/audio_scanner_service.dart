import 'package:melodix/domain/entities/audio_file.dart';

/// Recherche les fichiers audio accessibles sur l'appareil.
///
/// Lève uniquement des `Failure`.
abstract interface class AudioScannerService {
  Future<List<AudioFileStamp>> listAudioFiles();
}
