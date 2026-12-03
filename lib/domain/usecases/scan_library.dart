import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:melodix/domain/services/artwork_cache.dart';
import 'package:melodix/domain/services/audio_scanner_service.dart';
import 'package:melodix/domain/services/duplicate_key.dart';
import 'package:melodix/domain/services/metadata_extractor.dart';
import 'package:melodix/domain/usecases/library_scan_preferences.dart';

/// Scanne les fichiers audio de l'appareil et met la bibliothèque à jour.
///
/// Chaque lot est enregistré dans sa propre transaction et la liste des
/// fichiers à lire est recalculée à chaque scan (comparaison chemin, taille
/// et date de modification) : un scan interrompu reprend donc là où il
/// s'était arrêté, sans doublon ni donnée partielle.
///
/// Doublons logiques (même titre, artiste et durée) : un seul fichier est
/// indexé, le premier indexé ou, à défaut, le premier par ordre de chemin.
/// Les autres sont ignorés, jamais supprimés de l'appareil ; si le fichier
/// conservé disparaît, un autre prend sa place au scan suivant.
///
/// Les fichiers des dossiers exclus ne sont pas indexés ; ceux déjà indexés
/// sont retirés de la base (jamais de l'appareil).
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

    final preferences = LibraryScanPreferences(_settings);
    final minDuration = await preferences.minDuration();
    final excluded = await preferences.excludedFolders();
    final files = [
      for (final file in await _scanner.listAudioFiles())
        if (!excluded.excludes(file.path)) file,
    ];
    final indexed = await _library.indexedFiles();
    final indexedKeys = await _library.logicalKeys();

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
    toRead.sort((a, b) => a.path.compareTo(b.path));

    // Fichier conservé pour chaque clé de doublon ; les autres versions
    // déjà indexées et toujours présentes seront retirées de la base.
    final owners = <String, String>{};
    final duplicatePaths = <String>{};
    for (final MapEntry(key: key, value: paths) in indexedKeys.entries) {
      final present = paths.where(presentPaths.contains).toList()..sort();
      if (present.isNotEmpty) {
        owners[key] = present.first;
        duplicatePaths.addAll(present.skip(1));
      }
    }

    var added = 0;
    var updated = 0;
    var removed = 0;
    var skippedTooShort = 0;
    var skippedDuplicates = 0;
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
          case ExtractionSucceeded(:final metadata)
              when _isDuplicate(metadata, owners):
            skippedDuplicates++;
            if (indexed.containsKey(metadata.filePath)) {
              duplicatePaths.add(metadata.filePath);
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
    final excludedPaths = indexed.keys.where(excluded.excludes).toSet();
    if (duplicatePaths.isNotEmpty || excludedPaths.isNotEmpty) {
      removed += await _library.deleteTracks({
        ...duplicatePaths,
        ...excludedPaths,
      });
    }
    final missing = indexed.entries
        .where(
          (entry) =>
              !presentPaths.contains(entry.key) &&
              !excludedPaths.contains(entry.key),
        )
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
        skippedDuplicates: skippedDuplicates,
        failed: failed,
        elapsed: stopwatch.elapsed,
      ),
    );
  }

  /// Vrai si un autre fichier porte déjà la clé de doublon de [metadata] ;
  /// sinon [metadata] devient le fichier conservé pour cette clé.
  static bool _isDuplicate(TrackMetadata metadata, Map<String, String> owners) {
    final key = logicalTrackKey(
      title: metadata.title,
      artist: metadata.artistName,
      duration: metadata.duration,
    );
    return owners.putIfAbsent(key, () => metadata.filePath) !=
        metadata.filePath;
  }
}
