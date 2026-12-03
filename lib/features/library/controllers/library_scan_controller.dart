import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/datasources/system/artwork_cache_impl.dart';
import 'package:melodix/data/datasources/system/audio_metadata_extractor_impl.dart';
import 'package:melodix/data/datasources/system/file_system_audio_scanner.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/usecases/scan_library.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_scan_controller.g.dart';

/// État du scan de la bibliothèque.
final class LibraryScanState {
  const LibraryScanState({this.progress, this.lastReport, this.failure});

  /// Étape en cours, `null` hors scan.
  final ScanRunning? progress;

  /// Bilan du dernier scan terminé pendant la session.
  final ScanReport? lastReport;

  /// Échec du dernier scan.
  final Failure? failure;

  bool get isRunning => progress != null;
}

/// ViewModel du scan : un seul scan à la fois, progression en temps réel.
@Riverpod(keepAlive: true)
class LibraryScanController extends _$LibraryScanController {
  Future<void>? _running;
  bool _startupScanRequested = false;

  @override
  LibraryScanState build() => const LibraryScanState();

  /// Lance un scan, ou retourne celui déjà en cours.
  Future<void> scan(ScanMode mode) =>
      _running ??= _run(mode).whenComplete(() => _running = null);

  /// Lance un scan après celui en cours (réglages modifiés pendant un scan :
  /// ils doivent être pris en compte).
  Future<void> rescan(ScanMode mode) async {
    await _running;
    await scan(mode);
  }

  /// Scan incrémental lancé une seule fois par session, à l'ouverture de la
  /// bibliothèque.
  Future<void> scanOnStartup() {
    if (_startupScanRequested) {
      return Future.value();
    }
    _startupScanRequested = true;
    return scan(ScanMode.incremental);
  }

  Future<void> _run(ScanMode mode) async {
    final scanLibrary = ScanLibrary(
      library: ref.read(libraryRepositoryProvider),
      scanner: ref.read(audioScannerServiceProvider),
      extractor: ref.read(metadataExtractorProvider),
      artworkCache: ref.read(artworkCacheProvider),
      settings: ref.read(settingsRepositoryProvider),
    );
    final lastReport = state.lastReport;
    state = LibraryScanState(
      progress: const ScanRunning(ScanPhase.listing),
      lastReport: lastReport,
    );
    try {
      await for (final event in scanLibrary(mode)) {
        state = switch (event) {
          ScanRunning() => LibraryScanState(
            progress: event,
            lastReport: lastReport,
          ),
          ScanCompleted(:final report) => LibraryScanState(lastReport: report),
        };
      }
    } on Failure catch (failure) {
      state = LibraryScanState(lastReport: lastReport, failure: failure);
      // Filet de sécurité : une erreur imprévue (hors Failure) ne doit jamais
      // laisser le scan affiché comme « en cours ».
    } catch (error, stackTrace) {
      appLogger.e(
        'Scan interrompu par une erreur inattendue',
        error: error.runtimeType,
        stackTrace: stackTrace,
      );
      state = LibraryScanState(
        lastReport: lastReport,
        failure: const UnexpectedFailure('Scan interrompu'),
      );
    }
  }
}
