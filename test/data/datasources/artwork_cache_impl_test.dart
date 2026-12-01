import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/datasources/system/artwork_cache_impl.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('melodix_art_'));
  tearDown(() {
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  });

  String write(String name, int size, DateTime modified) {
    final file = File(p.join(directory.path, name))
      ..writeAsBytesSync(List.filled(size, 1))
      ..setLastModifiedSync(modified);
    return file.path;
  }

  test('supprime les pochettes non référencées', () async {
    final kept = write('a.jpg', 10, DateTime(2026));
    final orphan = write('b.jpg', 10, DateTime(2026));
    final cache = ArtworkCacheImpl(directory: () async => directory.path);

    final evicted = await cache.prune({kept});

    expect(evicted, isEmpty);
    expect(File(kept).existsSync(), isTrue);
    expect(File(orphan).existsSync(), isFalse);
  });

  test('évince les plus anciennes au-delà de la taille maximale', () async {
    final oldest = write('old.jpg', 60, DateTime(2024));
    final middle = write('mid.jpg', 60, DateTime(2025));
    final newest = write('new.jpg', 60, DateTime(2026));
    final cache = ArtworkCacheImpl(
      directory: () async => directory.path,
      maxBytes: 130,
    );

    final evicted = await cache.prune({oldest, middle, newest});

    expect(evicted, {oldest});
    expect(File(middle).existsSync(), isTrue);
    expect(File(newest).existsSync(), isTrue);
  });

  test(
    'fonctionne quand l’accès au dossier capture un objet non transférable',
    () async {
      // Reproduit le bug de F1 : le fournisseur du dossier capture une
      // référence Riverpod, qui ne peut pas être envoyée à un isolate.
      final port = ReceivePort();
      addTearDown(port.close);
      final orphan = write('orphelin.jpg', 10, DateTime(2026));
      final cache = ArtworkCacheImpl(
        directory: () async => port.hashCode >= 0 ? directory.path : '',
      );

      expect(await cache.prune({}), isEmpty);
      expect(File(orphan).existsSync(), isFalse);
    },
  );

  test('dossier absent : rien à faire', () {
    directory.deleteSync(recursive: true);

    expect(pruneArtworkDirectory(directory.path, {}, 10), isEmpty);
  });

  test('une erreur d’accès devient une StorageFailure', () async {
    final cache = ArtworkCacheImpl(
      directory: () async => throw const FileSystemException('refusé'),
    );

    await expectLater(cache.prune({}), throwsA(isA<StorageFailure>()));
  });
}
