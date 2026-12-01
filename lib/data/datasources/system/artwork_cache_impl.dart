import 'dart:io';
import 'dart:isolate';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/services/artwork_cache.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'artwork_cache_impl.g.dart';

/// Cache des pochettes dans le dossier de support de l'application (que le
/// système ne vide pas de lui-même), borné à [maxBytes].
final class ArtworkCacheImpl implements ArtworkCache {
  const ArtworkCacheImpl({
    required this._directory,
    this.maxBytes = defaultMaxBytes,
  });

  static const int defaultMaxBytes = 100 * 1024 * 1024;

  final Future<String> Function() _directory;
  final int maxBytes;

  @override
  Future<Set<String>> prune(Set<String> referenced) =>
      guardFailure('Nettoyage du cache des pochettes impossible', () async {
        final directory = await _directory();
        return _pruneInIsolate(directory, referenced, maxBytes);
      }, toFailure: StorageFailure.new);
}

/// Fonction de niveau supérieur : la fermeture envoyée à l'isolate ne
/// capture que ses paramètres, jamais l'instance (qui référence Riverpod et
/// n'est pas transférable entre isolates).
Future<Set<String>> _pruneInIsolate(
  String directory,
  Set<String> referenced,
  int maxBytes,
) => Isolate.run(() => pruneArtworkDirectory(directory, referenced, maxBytes));

/// Supprime les fichiers non référencés de [directory], puis les plus
/// anciens tant que la taille totale dépasse [maxBytes]. Retourne les
/// fichiers référencés évincés.
Set<String> pruneArtworkDirectory(
  String directory,
  Set<String> referenced,
  int maxBytes,
) {
  final folder = Directory(directory);
  if (!folder.existsSync()) {
    return const {};
  }
  final kept = <(File, FileStat)>[];
  for (final entity in folder.listSync(followLinks: false)) {
    if (entity is! File) {
      continue;
    }
    if (referenced.contains(entity.path)) {
      kept.add((entity, entity.statSync()));
    } else {
      entity.deleteSync();
    }
  }
  var total = kept.fold<int>(0, (sum, entry) => sum + entry.$2.size);
  if (total <= maxBytes) {
    return const {};
  }
  kept.sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
  final evicted = <String>{};
  for (final (file, stat) in kept) {
    if (total <= maxBytes) {
      break;
    }
    file.deleteSync();
    total -= stat.size;
    evicted.add(file.path);
  }
  return evicted;
}

/// Dossier des pochettes, créé au premier accès.
@Riverpod(keepAlive: true)
Future<String> artworkDirectory(Ref ref) =>
    guardFailure('Création du dossier des pochettes impossible', () async {
      final support = await getApplicationSupportDirectory();
      final directory = Directory(p.join(support.path, 'artwork'));
      await directory.create(recursive: true);
      return directory.path;
    }, toFailure: StorageFailure.new);

@Riverpod(keepAlive: true)
ArtworkCache artworkCache(Ref ref) => ArtworkCacheImpl(
  directory: () => ref.read(artworkDirectoryProvider.future),
);
