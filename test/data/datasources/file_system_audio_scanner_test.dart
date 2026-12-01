import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/datasources/system/file_system_audio_scanner.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('melodix_scan_'));
  tearDown(() => root.deleteSync(recursive: true));

  File touch(String relative, [String content = 'audio']) =>
      File(p.joinAll([root.path, ...relative.split('/')]))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);

  List<String> relativePaths(Iterable<String> paths) => [
    for (final path in paths)
      p.relative(path, from: root.path).replaceAll(r'\', '/'),
  ]..sort();

  test('trouve les fichiers audio et ignore le reste', () async {
    touch('Music/a.mp3');
    touch('Music/b.FLAC');
    touch('Music/notes.txt');
    touch('Music/Live/2024/c.ogg');
    touch('.cache/d.mp3');
    touch('Music/.e.mp3');
    touch('WhatsApp/.nomedia', '');
    touch('WhatsApp/f.opus');
    touch('Android/data/g.mp3');

    final files = await FileSystemAudioScanner(roots: () async => [root.path])
        .listAudioFiles();

    expect(relativePaths(files.map((file) => file.path)), [
      'Music/Live/2024/c.ogg',
      'Music/a.mp3',
      'Music/b.FLAC',
    ]);
    final a = files.firstWhere((file) => file.path.endsWith('a.mp3'));
    expect(a.size, 5);
    expect(a.modified, File(a.path).lastModifiedSync());
  });

  test('un dossier Android hors racine est parcouru', () {
    touch('Music/Android/a.mp3');

    expect(
      relativePaths(listAudioFilesSync([root.path]).map((file) => file.path)),
      ['Music/Android/a.mp3'],
    );
  });

  test('racine absente ou listée deux fois : sans erreur ni doublon', () {
    touch('a.mp3');

    final files = listAudioFilesSync([
      root.path,
      root.path,
      p.join(root.path, 'absent'),
    ]);

    expect(files, hasLength(1));
  });

  test('les racines peuvent capturer un objet non transférable', () async {
    final port = ReceivePort();
    addTearDown(port.close);
    touch('a.mp3');
    final scanner = FileSystemAudioScanner(
      roots: () async => [if (port.hashCode >= 0) root.path],
    );

    expect(await scanner.listAudioFiles(), hasLength(1));
  });

  test('une erreur de racines devient une StorageFailure', () async {
    final scanner = FileSystemAudioScanner(
      roots: () async => throw const FileSystemException('refusé'),
    );

    await expectLater(scanner.listAudioFiles(), throwsA(isA<StorageFailure>()));
  });
}
