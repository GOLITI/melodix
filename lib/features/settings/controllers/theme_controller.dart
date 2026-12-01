import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/theme_preference.dart';
import 'package:melodix/domain/usecases/set_theme_preference.dart';
import 'package:melodix/domain/usecases/watch_theme_preference.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_controller.g.dart';

/// ViewModel du thème : expose la préférence persistée et permet de la
/// modifier. Partagé par l'écran des paramètres et le widget racine.
@Riverpod(keepAlive: true)
class ThemeController extends _$ThemeController {
  @override
  Stream<ThemePreference> build() =>
      WatchThemePreference(ref.watch(settingsRepositoryProvider))();

  Future<void> select(ThemePreference preference) async {
    try {
      await SetThemePreference(ref.read(settingsRepositoryProvider))(
        preference,
      );
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
    }
  }
}
