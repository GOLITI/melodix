import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/datasources/system/audio_metadata_extractor_impl.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:path/path.dart' as p;

import '../../helpers/library_fakes.dart';

/// WAV PCM 16 bits mono de [seconds] secondes de silence, sans balise.
Uint8List silentWav(int seconds, {int sampleRate = 8000}) {
  final dataLength = seconds * sampleRate * 2;
  final bytes = ByteData(44 + dataLength);
  void ascii(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataLength, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, dataLength, Endian.little);
  return bytes.buffer.asUint8List();
}

void main() {
  late Directory directory;
  late Directory artwork;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('melodix_meta_');
    artwork = Directory(p.join(directory.path, 'artwork'))..createSync();
  });
  tearDown(() => directory.deleteSync(recursive: true));

  group('extract', () {
    test('lit un fichier sans balise et applique les replis', () async {
      final file = File(p.join(directory.path, 'Mon morceau.wav'))
        ..writeAsBytesSync(silentWav(2));
      final extractor = AudioMetadataExtractorImpl(
        artworkDirectory: () async => artwork.path,
        workers: 2,
      );

      final [result] = await extractor.extract([
        stamp(file.path, size: file.lengthSync()),
      ]);

      final metadata = (result as ExtractionSucceeded).metadata;
      expect(metadata.title, 'Mon morceau');
      expect(metadata.artistName, isEmpty);
      expect(metadata.albumTitle, isEmpty);
      expect(metadata.format, 'WAV');
      expect(metadata.artworkPath, isNull);
    });

    test('un fichier illisible échoue sans bloquer les autres', () async {
      final broken = File(p.join(directory.path, 'faux.mp3'))
        ..writeAsStringSync('pas de l’audio');
      final valid = File(p.join(directory.path, 'vrai.wav'))
        ..writeAsBytesSync(silentWav(1));
      final extractor = AudioMetadataExtractorImpl(
        artworkDirectory: () async => artwork.path,
        workers: 2,
      );

      final results = await extractor.extract([
        stamp(broken.path),
        stamp(p.join(directory.path, 'absent.mp3')),
        stamp(valid.path),
      ]);

      expect(results.map((result) => result.path), [
        broken.path,
        p.join(directory.path, 'absent.mp3'),
        valid.path,
      ]);
      expect(results[0], isA<ExtractionFailed>());
      expect(results[1], isA<ExtractionFailed>());
      expect(results[2], isA<ExtractionSucceeded>());
    });

    test('liste vide : aucun travail', () async {
      final extractor = AudioMetadataExtractorImpl(
        artworkDirectory: () async => throw StateError('non appelé'),
      );

      expect(await extractor.extract([]), isEmpty);
    });

    test('dossier des pochettes inaccessible : StorageFailure', () async {
      final extractor = AudioMetadataExtractorImpl(
        artworkDirectory: () async => throw const FileSystemException('refusé'),
      );

      await expectLater(
        extractor.extract([stamp('/a.mp3')]),
        throwsA(isA<StorageFailure>()),
      );
    });
  });

  group('pochettes', () {
    test('clé stable par album, insensible à la casse et aux accents', () {
      final key = artworkKeyOf(
        buildMetadata('/a', album: 'Été', artist: 'Zaz'),
      );

      expect(key, hasLength(16));
      expect(
        artworkKeyOf(buildMetadata('/b', album: 'ete', artist: 'ZAZ')),
        key,
      );
      expect(
        artworkKeyOf(buildMetadata('/c', album: 'Hiver', artist: 'Zaz')),
        isNot(key),
      );
      expect(artworkKeyOf(buildMetadata('/d', album: '')), isNull);
    });

    test('une grande image est réduite à 512 px en JPEG', () {
      final target = p.join(artwork.path, 'grande.jpg');
      final png = img.encodePng(img.Image(width: 1200, height: 800));

      expect(writeArtwork(png, target), isTrue);

      final saved = img.decodeJpg(File(target).readAsBytesSync())!;
      expect(saved.width, artworkSize);
      expect(saved.height, 341);
      expect(File('$target.tmp').existsSync(), isFalse);
    });

    test('une image portrait est réduite sur sa hauteur', () {
      final target = p.join(artwork.path, 'portrait.jpg');
      final png = img.encodePng(img.Image(width: 600, height: 1024));

      expect(writeArtwork(png, target), isTrue);

      expect(
        img.decodeJpg(File(target).readAsBytesSync())!.height,
        artworkSize,
      );
    });

    test('un petit JPEG est conservé tel quel', () {
      final target = p.join(artwork.path, 'petite.jpg');
      final jpeg = img.encodeJpg(img.Image(width: 300, height: 300));

      expect(writeArtwork(jpeg, target), isTrue);

      expect(File(target).readAsBytesSync(), jpeg);
    });

    test('un petit PNG est converti en JPEG sans redimensionnement', () {
      final target = p.join(artwork.path, 'petite_png.jpg');
      final png = img.encodePng(img.Image(width: 100, height: 100));

      expect(writeArtwork(png, target), isTrue);

      expect(img.decodeJpg(File(target).readAsBytesSync())!.width, 100);
    });

    test('des données invalides ou vides sont refusées', () {
      final target = p.join(artwork.path, 'invalide.jpg');

      expect(writeArtwork(Uint8List.fromList([1, 2, 3]), target), isFalse);
      expect(writeArtwork(Uint8List(0), target), isFalse);
      expect(File(target).existsSync(), isFalse);
    });
  });
}
