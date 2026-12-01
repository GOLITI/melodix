import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:melodix/domain/services/artwork_cache.dart';
import 'package:melodix/domain/services/audio_scanner_service.dart';
import 'package:melodix/domain/services/metadata_extractor.dart';

/// Scanne les fichiers audio de l'appareil et met la bibliothèque à jour.
///
/// Chaque lot est enregistré dans sa propre transaction et la liste des
/// fichiers à lire est recalculée à chaque scan (comparaison chemin, taille
/// et date de modification) : un scan interrompu reprend donc là où il
/// s'était arrêté, sans doublon ni donnée partielle.
final class ScanLibrary {
  const ScanLibrary({
    required this._library,
    required this._scanner,
    required this._extractor,
    required this._artworkCache,
    required this._settings,
    this._clock = DateTime.now,
    this.batchSize = 200,
  });

  /// Durée minimale par défaut d'un fichier indexé.
  static const Duration defaultMinDuration = Duration(seconds: 30);

  final LibraryRepository _library;
  final AudioScannerService _scanner;
  final MetadataExtractor _extractor;
  final ArtworkCache _artworkCache;
  final SettingsRepository _settings;
  final DateTime Function() _clock;

  /// Nombre de fichiers lus puis enregistrés ensemble.
  final int batchSize;

  /// Lance un scan. Le flux se termine par un [ScanCompleted] ; il émet une
  /// `Failure` si le scan échoue.
  Stream<ScanProgress> call(ScanMode mode) async* {
    final stopwatch = Stopwatch()..start();
    yield const ScanRunning(ScanPhase.listing);

    final minDuration = await _minDuration();
    final files = await _scanner.listAudioFiles();
    final indexed = await _library.indexedFiles();

    final presentPaths = <String>{};
    final toRead = <AudioFileStamp>[];
    for (final file in files) {
      if (!presentPaths.add(file.path)) {
        continue;
      }
      final known = indexed[file.path];
      if (mode == ScanMode.full ||
          known == null ||
          !known.isAvailable ||
          !known.stamp.hasSameContentAs(file)) {
        toRead.add(file);
      }
    }

    var added = 0;
    var updated = 0;
    var removed = 0;
    var skippedTooShort = 0;
    var failed = 0;
    yield ScanRunning(ScanPhase.reading, total: toRead.length);

    for (var start = 0; start < toRead.length; start += batchSize) {
      final end = start + batchSize < toRead.length
          ? start + batchSize
          : toRead.length;
      final results = await _extractor.extract(toRead.sublist(start, end));

      final toSave = <TrackMetadata>[];
      final tooShortIndexed = <String>[];
      for (final result in results) {
        switch (result) {
          case ExtractionSucceeded(:final metadata)
              when metadata.duration < minDuration:
            skippedTooShort++;
            if (indexed.containsKey(metadata.filePath)) {
              tooShortIndexed.add(metadata.filePath);
            }
          case ExtractionSucceeded(:final metadata):
            toSave.add(metadata);
            if (indexed.containsKey(metadata.filePath)) {
              updated++;
            } else {
              added++;
            }
          case ExtractionFailed():
            failed++;
        }
      }

      await _library.saveTracks(toSave);
      if (tooShortIndexed.isNotEmpty) {
        removed += await _library.deleteTracks(tooShortIndexed);
      }
      yield ScanRunning(
        ScanPhase.reading,
        processed: end,
        total: toRead.length,
      );
    }

    yield const ScanRunning(ScanPhase.finishing);
    final missing = indexed.entries
        .where((entry) => !presentPaths.contains(entry.key))
        .toList();
    final newlyMissing = [
      for (final entry in missing)
        if (entry.value.isAvailable) entry.key,
    ];
    await _library.markUnavailable(newlyMissing);
    if (mode == ScanMode.full) {
      // Absence confirmée : le fichier manquait déjà au scan précédent.
      removed += await _library.deleteTracks([
        for (final entry in missing)
          if (!entry.value.isAvailable) entry.key,
      ]);
    }

    final evicted = await _artworkCache.prune(await _library.artworkPaths());
    if (evicted.isNotEmpty) {
      await _library.clearArtwork(evicted);
    }

    await _settings.write(
      SettingKeys.libraryLastScanAt,
      _clock().millisecondsSinceEpoch.toString(),
    );
    yield ScanCompleted(
      ScanReport(
        mode: mode,
        added: added,
        updated: updated,
        markedUnavailable: newlyMissing.length,
        removed: removed,
        skippedTooShort: skippedTooShort,
        failed: failed,
        elapsed: stopwatch.elapsed,
      ),
    );
  }

  Future<Duration> _minDuration() async {
    final stored = await _settings.read(SettingKeys.libraryMinDurationSeconds);
    final seconds = int.tryParse(stored ?? '');
    return seconds == null || seconds < 0
        ? defaultMinDuration
        : Duration(seconds: seconds);
  }
}
