import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/data/mappers/audio_metadata_mapper.dart';

import '../../helpers/library_fakes.dart';

void main() {
  const path = '/storage/emulated/0/Music/Daft Punk - Get Lucky.flac';
  final file = stamp(path, size: 3000);

  AudioMetadata metadata() => AudioMetadata(file: File(path));

  test('toutes les balises présentes', () {
    final tags = metadata()
      ..title = 'Get Lucky'
      ..artist = 'Daft Punk'
      ..album = 'Random Access Memories'
      ..albumArtist = 'Daft Punk'
      ..duration = const Duration(minutes: 6, seconds: 9)
      ..trackNumber = 8
      ..discNumber = 1
      ..year = DateTime(2013)
      ..genres = ['Disco']
      ..bitrate = 1411000;

    final mapped = AudioMetadataMapper.map(tags, file, artworkPath: '/c.jpg');

    expect(mapped.title, 'Get Lucky');
    expect(mapped.artistName, 'Daft Punk');
    expect(mapped.albumTitle, 'Random Access Memories');
    expect(mapped.albumArtistName, 'Daft Punk');
    expect(mapped.duration, const Duration(minutes: 6, seconds: 9));
    expect(mapped.trackNumber, 8);
    expect(mapped.discNumber, 1);
    expect(mapped.year, 2013);
    expect(mapped.genre, 'Disco');
    expect(mapped.bitrateKbps, 1411);
    expect(mapped.format, 'FLAC');
    expect(mapped.fileSize, 3000);
    expect(mapped.dateModified, file.modified);
    expect(mapped.artworkPath, '/c.jpg');
  });

  test('balises manquantes : valeurs de repli lisibles', () {
    final mapped = AudioMetadataMapper.map(metadata(), file);

    expect(mapped.title, 'Daft Punk - Get Lucky');
    expect(mapped.artistName, isEmpty);
    expect(mapped.albumTitle, isEmpty);
    expect(mapped.albumArtistName, isEmpty);
    expect(mapped.duration, Duration.zero);
    expect(mapped.trackNumber, isNull);
    expect(mapped.discNumber, isNull);
    expect(mapped.year, isNull);
    expect(mapped.genre, isNull);
    expect(mapped.bitrateKbps, isNull);
    expect(mapped.artworkPath, isNull);
  });

  test('balises vides ou hors bornes ignorées', () {
    final tags = metadata()
      ..title = '   '
      ..artist = '\u0000\u0007'
      ..album = ''
      ..year = DateTime(0)
      ..trackNumber = 0
      ..discNumber = -1
      ..genres = ['', '  ', 'Rock']
      ..bitrate = 0
      ..duration = const Duration(seconds: -5);
    tags.performers.add('Invité');

    final mapped = AudioMetadataMapper.map(tags, file);

    expect(mapped.title, 'Daft Punk - Get Lucky');
    expect(mapped.artistName, 'Invité');
    expect(mapped.albumArtistName, 'Invité');
    expect(mapped.albumTitle, isEmpty);
    expect(mapped.year, isNull);
    expect(mapped.trackNumber, isNull);
    expect(mapped.discNumber, isNull);
    expect(mapped.genre, 'Rock');
    expect(mapped.bitrateKbps, isNull);
    expect(mapped.duration, Duration.zero);
  });

  test('textes assainis : caractères de contrôle, espaces, longueur', () {
    expect(AudioMetadataMapper.cleanText('  Daft\u0000\nPunk\t '), 'Daft Punk');
    expect(
      AudioMetadataMapper.cleanText('a' * 1000),
      hasLength(AudioMetadataMapper.maxTextLength),
    );
    expect(AudioMetadataMapper.cleanText(null), isNull);
  });

  test('débit en kbit/s conservé, en bit/s converti', () {
    expect(AudioMetadataMapper.bitrateInKbps(320), 320);
    expect(AudioMetadataMapper.bitrateInKbps(320000), 320);
    expect(AudioMetadataMapper.bitrateInKbps(-1), isNull);
  });

  test('format et titre de repli selon le nom du fichier', () {
    expect(AudioMetadataMapper.formatOf('/a/b.m4a'), 'M4A');
    expect(AudioMetadataMapper.formatOf('/a/sans_extension'), 'AUDIO');
    expect(AudioMetadataMapper.fileTitle('/a/Intro.mp3'), 'Intro');
  });
}
