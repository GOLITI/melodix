import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/usecases/track_filter_preference.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'track_filter_controller.g.dart';

/// ViewModel des filtres des morceaux, partagés par l'onglet Morceaux et la
/// recherche, et restaurés au redémarrage.
@Riverpod(keepAlive: true)
class TrackFilterController extends _$TrackFilterController {
  TrackFilterPreference get _preference =>
      TrackFilterPreference(ref.read(settingsRepositoryProvider));

  @override
  Stream<TrackFilter> build() {
    ref.watch(settingsRepositoryProvider);
    return _preference.watch();
  }

  Future<void> apply(TrackFilter filter) async {
    try {
      await _preference.save(filter);
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
    }
  }
}

/// Genres et dossiers proposés par la feuille de filtres.
@riverpod
Stream<FilterOptions> filterOptions(Ref ref) =>
    ref.watch(libraryRepositoryProvider).watchFilterOptions();
