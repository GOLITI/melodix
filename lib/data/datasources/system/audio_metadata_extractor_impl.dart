import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:image/image.dart' as img;
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/datasources/system/artwork_cache_impl.dart';
import 'package:melodix/data/mappers/audio_metadata_mapper.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/services/metadata_extractor.dart';
import 'package:melodix/domain/services/text_normalizer.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'audio_metadata_extractor_impl.g.dart';

/// [MetadataExtractor] fondé sur `audio_metadata_reader` (Dart pur).
///
/// Les fichiers sont répartis entre plusieurs isolates pour ne jamais
/// bloquer l'interface. La pochette n'est lue qu'une fois par album, puis
/// redimensionnée et enregistrée dans le cache disque.
final class AudioMetadataExtractorImpl implements MetadataExtractor {
  AudioMetadataExtractorImpl({required this._artworkDirectory, int? workers})
    : _workers =
          workers ?? math.max(1, math.min(4, Platform.numberOfProcessors - 1));

  final Future<String> Function() _artworkDirectory;
  final int _workers;

  @override
  Future<List<ExtractionResult>> extract(List<AudioFileStamp> files) {
    if (files.isEmpty) {
      return Future.value(const []);
    }
    return guardFailure('Lecture des métadonnées impossible', () async {
      final directory = await _artworkDirectory();
      final chunkSize = (files.length / _workers).ceil();
      final chunks = [
        for (var start = 0; start < files.length; start += chunkSize)
          files.sublist(start, math.min(start + chunkSize, files.length)),
      ];
      final results = await Future.wait([
        for (final chunk in chunks) _extractInIsolate(chunk, directory),
      ]);
      return [for (final result in results) ...result];
    }, toFailure: StorageFailure.new);
  }
}

/// Fonction de niveau supérieur : la fermeture envoyée à l'isolate ne
/// capture que ses deux paramètres.
Future<List<ExtractionResult>> _extractInIsolate(
  List<AudioFileStamp> files,
  String artworkDirectory,
) => Isolate.run(() => extractFiles(files, artworkDirectory));

/// Côté de la pochette enregistrée, en pixels.
const int artworkSize = 512;

/// Taille maximale d'une image intégrée acceptée (protection mémoire).
const int _maxEmbeddedPictureBytes = 8 * 1024 * 1024;

/// Lit les métadonnées de [files] (exécuté dans un isolate).
List<ExtractionResult> extractFiles(
  List<AudioFileStamp> files,
  String artworkDirectory,
) {
  final attemptedArtwork = <String>{};
  return [
    for (final file in files)
      _extractOne(file, artworkDirectory, attemptedArtwork),
  ];
}

ExtractionResult _extractOne(
  AudioFileStamp file,
  String artworkDirectory,
  Set<String> attemptedArtwork,
) {
  try {
    final audioFile = File(file.path);
    final metadata = readMetadata(audioFile);
    final mapped = AudioMetadataMapper.map(metadata, file);
    final key = artworkKeyOf(mapped);
    if (key == null) {
      return ExtractionSucceeded(mapped);
    }
    final target = p.join(artworkDirectory, '$key.jpg');
    var hasArtwork = File(target).existsSync();
    if (!hasArtwork && attemptedArtwork.add(key)) {
      final pictures = readMetadata(audioFile, getImage: true).pictures;
      final cover = _selectCover(pictures);
      hasArtwork = cover != null && writeArtwork(cover, target);
    }
    return ExtractionSucceeded(
      hasArtwork
          ? AudioMetadataMapper.map(metadata, file, artworkPath: target)
          : mapped,
    );
  } on Object catch (error) {
    // Fichier corrompu ou format non reconnu : toute erreur du lecteur de
    // balises (exception ou erreur de bornes) devient un échec comptabilisé
    // dans le rapport de scan.
    // Le message d'erreur peut contenir le chemin : seul le type est logué.
    appLogger.w('Fichier audio illisible (${error.runtimeType})');
    return ExtractionFailed(file.path);
  }
}

/// Clé de cache de la pochette d'un album, ou `null` si l'album est
/// inconnu (ses morceaux n'ont alors pas de pochette commune).
String? artworkKeyOf(TrackMetadata metadata) {
  if (metadata.albumTitle.isEmpty) {
    return null;
  }
  final source =
      '${normalizeText(metadata.albumArtistName)}\u0000'
      '${normalizeText(metadata.albumTitle)}';
  // FNV-1a 64 bits : clé stable et courte, sans dépendance cryptographique.
  // Les entiers Dart natifs font 64 bits : la multiplication boucle modulo
  // 2^64, comme l'exige l'algorithme.
  var hash = 0xcbf29ce484222325;
  for (final unit in source.codeUnits) {
    hash = (hash ^ unit) * 0x100000001b3;
  }
  return hash.toUnsigned(64).toRadixString(16).padLeft(16, '0');
}

Uint8List? _selectCover(List<Picture> pictures) {
  if (pictures.isEmpty) {
    return null;
  }
  final front = pictures.where((p) => p.pictureType == PictureType.coverFront);
  return (front.firstOrNull ?? pictures.first).bytes;
}

/// Enregistre [bytes] en JPEG d'au plus [artworkSize] pixels de côté.
/// Écrit d'abord un fichier temporaire puis le renomme : le cache ne
/// contient jamais d'image partielle.
bool writeArtwork(Uint8List bytes, String target) {
  if (bytes.isEmpty || bytes.length > _maxEmbeddedPictureBytes) {
    return false;
  }
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (decoder == null || info == null) {
    return false;
  }
  final Uint8List output;
  if (decoder is img.JpegDecoder &&
      math.max(info.width, info.height) <= artworkSize) {
    output = bytes;
  } else {
    final image = decoder.decode(bytes);
    if (image == null) {
      return false;
    }
    final resized = math.max(image.width, image.height) <= artworkSize
        ? image
        : image.width >= image.height
        ? img.copyResize(
            image,
            width: artworkSize,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: artworkSize,
            interpolation: img.Interpolation.average,
          );
    output = img.encodeJpg(resized, quality: 85);
  }
  final temporary = File('$target.tmp')..writeAsBytesSync(output, flush: true);
  temporary.renameSync(target);
  return true;
}

@Riverpod(keepAlive: true)
MetadataExtractor metadataExtractor(Ref ref) => AudioMetadataExtractorImpl(
  artworkDirectory: () => ref.read(artworkDirectoryProvider.future),
);
