import 'package:audio_service/audio_service.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/audio/just_audio_player.dart';
import 'package:melodix/data/audio/melodix_audio_handler.dart';
import 'package:melodix/data/repositories/history_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/playback_session_repository_impl.dart';
import 'package:melodix/domain/services/queue_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'audio_handler_provider.g.dart';

/// Lecteur unique de l'application, enregistré auprès d'`audio_service`
/// (service de premier plan, notification, écran verrouillé, Bluetooth).
///
/// Initialisé une fois au démarrage (`main.dart`), puis restauré dans
/// l'état de la session précédente. Remplacé dans les tests.
@Riverpod(keepAlive: true)
Future<MelodixAudioHandler> audioHandler(Ref ref) async {
  MelodixAudioHandler build() => MelodixAudioHandler(
    player: JustAudioPlayer(),
    queue: QueueManager(),
    session: ref.read(playbackSessionRepositoryProvider),
    library: ref.read(libraryRepositoryProvider),
    history: ref.read(historyRepositoryProvider),
  );

  MelodixAudioHandler handler;
  try {
    await configureMusicSession();
    handler = await AudioService.init(
      builder: build,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.goliti.melodix.playback',
        androidNotificationChannelName: 'Lecture',
        androidNotificationOngoing: true,
      ),
    );
  } on Exception catch (error, stackTrace) {
    // Sans service système, la lecture reste possible dans l'application.
    appLogger.e(
      'Lecture en arrière-plan indisponible',
      error: error.runtimeType,
      stackTrace: stackTrace,
    );
    handler = build();
  }
  await handler.restoreSession();
  return handler;
}
