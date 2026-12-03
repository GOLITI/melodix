import 'dart:async';

import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/excluded_folders.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/usecases/library_scan_preferences.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_settings_controller.g.dart';

@Riverpod(keepAlive: true)
LibraryScanPreferences libraryScanPreferences(Ref ref) =>
    LibraryScanPreferences(ref.watch(settingsRepositoryProvider));

/// Durée minimale d'un morceau indexé.
@riverpod
Stream<Duration> minTrackDuration(Ref ref) =>
    ref.watch(libraryScanPreferencesProvider).watchMinDuration();

/// Dossiers exclus de la bibliothèque.
@riverpod
Stream<ExcludedFolders> excludedFolders(Ref ref) =>
    ref.watch(libraryScanPreferencesProvider).watchExcludedFolders();

/// Réglages de l'analyse de la bibliothèque. Chaque changement est
/// enregistré puis appliqué par une nouvelle analyse.
///
/// Les commandes lèvent une `Failure` si l'enregistrement échoue.
@Riverpod(keepAlive: true)
class LibrarySettings extends _$LibrarySettings {
  @override
  void build() {}

  LibraryScanPreferences get _preferences =>
      ref.read(libraryScanPreferencesProvider);

  /// Change la durée minimale. Analyse complète : les morceaux déjà indexés
  /// devenus trop courts doivent être relus pour être retirés.
  Future<void> setMinDuration(Duration duration) async {
    await _preferences.saveMinDuration(duration);
    _rescan(ScanMode.full);
  }

  Future<void> exclude(String folder) =>
      _updateFolders((folders) => folders.add(folder));

  Future<void> include(String folder) =>
      _updateFolders((folders) => folders.remove(folder));

  Future<void> _updateFolders(
    ExcludedFolders Function(ExcludedFolders folders) change,
  ) async {
    final current = await _preferences.excludedFolders();
    await _preferences.saveExcludedFolders(change(current));
    _rescan(ScanMode.incremental);
  }

  void _rescan(ScanMode mode) =>
      unawaited(ref.read(libraryScanControllerProvider.notifier).rescan(mode));
}
