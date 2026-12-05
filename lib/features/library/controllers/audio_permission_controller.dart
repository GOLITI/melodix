import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/datasources/system/permission_service_impl.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'audio_permission_controller.g.dart';

/// ViewModel de l'accès aux fichiers audio.
@Riverpod(keepAlive: true)
class AudioPermissionController extends _$AudioPermissionController {
  bool _notificationsRequested = false;

  @override
  Future<AudioPermissionStatus> build() =>
      ref.watch(permissionServiceProvider).audioStatus();

  /// Affiche la demande système.
  Future<void> request() async {
    state = await AsyncValue.guard(
      ref.read(permissionServiceProvider).requestAudio,
    );
  }

  /// Relit l'état, par exemple au retour des réglages système.
  ///
  /// Android ne distingue un refus définitif qu'au moment d'une demande :
  /// une simple vérification renvoie « refusé ». Un refus définitif connu
  /// n'est donc pas rétrogradé en simple refus.
  Future<void> refresh() async {
    final previous = state.value;
    final next = await AsyncValue.guard(
      ref.read(permissionServiceProvider).audioStatus,
    );
    if (previous == AudioPermissionStatus.permanentlyDenied &&
        next.value == AudioPermissionStatus.denied) {
      return;
    }
    state = next;
  }

  /// Demande l'autorisation des notifications, une fois par session : sans
  /// elle, certains systèmes masquent la notification de lecture puis
  /// arrêtent la musique en arrière-plan. Un échec n'empêche pas la
  /// lecture : il est journalisé.
  Future<void> requestNotificationsOnce() async {
    if (_notificationsRequested) {
      return;
    }
    _notificationsRequested = true;
    try {
      await ref.read(permissionServiceProvider).requestNotifications();
    } on Failure catch (failure, stackTrace) {
      appLogger.w(
        'Autorisation des notifications indisponible',
        error: failure,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> openSettings() async {
    try {
      await ref.read(permissionServiceProvider).openSettings();
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
    }
  }
}
