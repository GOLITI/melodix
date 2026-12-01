import 'dart:io';
import 'dart:isolate';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/services/audio_scanner_service.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'file_system_audio_scanner.g.dart';

/// Parcourt le stockage partagé de l'appareil à la recherche de fichiers
/// audio (Android : `READ_MEDIA_AUDIO` donne accès aux fichiers audio par
/// leur chemin).
///
/// Ignorés : dossiers cachés, dossiers contenant un fichier `.nomedia`
/// (convention Android) et dossier `Android/` (données des applications).
/// Les liens symboliques ne sont pas suivis : le parcours ne peut pas
/// sortir des racines.
final class FileSystemAudioScanner implements AudioScannerService {
  const FileSystemAudioScanner({required this._roots});

  final Future<List<String>> Function() _roots;

  @override
  Future<List<AudioFileStamp>> listAudioFiles() =>
      guardFailure('Parcours des fichiers audio impossible', () async {
        final roots = await _roots();
        return _listInIsolate(roots);
      }, toFailure: StorageFailure.new);
}

/// Fonction de niveau supérieur : la fermeture envoyée à l'isolate ne
/// capture que [roots], jamais l'instance.
Future<List<AudioFileStamp>> _listInIsolate(List<String> roots) =>
    Isolate.run(() => listAudioFilesSync(roots));

/// Extensions indexées (formats audio lus par le lecteur de balises).
const Set<String> audioExtensions = {
  '.mp3',
  '.flac',
  '.m4a',
  '.ogg',
  '.opus',
  '.wav',
  '.aif',
  '.aiff',
  '.aifc',
  '.ape',
};

/// Profondeur maximale de dossiers parcourue sous une racine.
const int maxScanDepth = 24;

/// Parcours synchrone (exécuté dans un isolate).
List<AudioFileStamp> listAudioFilesSync(List<String> roots) {
  final results = <AudioFileStamp>[];
  final seen = <String>{};
  final pending = [for (final root in roots) (Directory(root), 0)];
  while (pending.isNotEmpty) {
    final (directory, depth) = pending.removeLast();
    final List<FileSystemEntity> entries;
    try {
      entries = directory.listSync(followLinks: false);
    } on FileSystemException {
      // Dossier inaccessible (droits, volume retiré) : ignoré.
      continue;
    }
    if (entries.any(
      (entry) => entry is File && p.basename(entry.path) == '.nomedia',
    )) {
      continue;
    }
    for (final entry in entries) {
      final name = p.basename(entry.path);
      if (name.startsWith('.')) {
        continue;
      }
      if (entry is Directory) {
        if (!(depth == 0 && name == 'Android') && depth < maxScanDepth) {
          pending.add((entry, depth + 1));
        }
      } else if (entry is File &&
          audioExtensions.contains(p.extension(name).toLowerCase()) &&
          seen.add(entry.path)) {
        try {
          final stat = entry.statSync();
          results.add(
            AudioFileStamp(
              path: entry.path,
              size: stat.size,
              modified: stat.modified,
            ),
          );
        } on FileSystemException {
          continue;
        }
      }
    }
  }
  return results;
}

/// Racines Android : stockage interne partagé et volumes amovibles
/// (cartes SD), montés sous `/storage`.
Future<List<String>> androidStorageRoots() async {
  final roots = ['/storage/emulated/0'];
  try {
    await for (final entry in Directory('/storage').list(followLinks: false)) {
      final name = p.basename(entry.path);
      if (entry is Directory && name != 'emulated' && name != 'self') {
        roots.add(entry.path);
      }
    }
  } on FileSystemException {
    appLogger.d('Volumes amovibles non listables : stockage interne seul');
  }
  return roots;
}

@Riverpod(keepAlive: true)
AudioScannerService audioScannerService(Ref ref) =>
    const FileSystemAudioScanner(roots: androidStorageRoots);
