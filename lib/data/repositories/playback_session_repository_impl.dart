import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/playback_dao.dart';
import 'package:melodix/data/database/daos/settings_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/playback_session_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playback_session_repository_impl.g.dart';

/// Session de lecture : file dans `queue_items`, état dans `settings`.
final class PlaybackSessionRepositoryImpl implements PlaybackSessionRepository {
  const PlaybackSessionRepositoryImpl(this._playback, this._settings);

  final PlaybackDao _playback;
  final SettingsDao _settings;

  @override
  Future<PlaybackSession?> load() =>
      guardFailure('Lecture de la session impossible', () async {
        final queue = await _playback.loadQueue();
        if (queue.isEmpty) {
          return null;
        }
        // Rangs recalculés : des morceaux ont pu être supprimés depuis.
        final sortedOriginal = [for (final (_, rank) in queue) rank]..sort();
        final rankOf = {
          for (var index = 0; index < sortedOriginal.length; index++)
            sortedOriginal[index]: index,
        };
        final values = await Future.wait([
          _settings.readValue(SettingKeys.playbackCurrentIndex),
          _settings.readValue(SettingKeys.playbackPositionMs),
          _settings.readValue(SettingKeys.playbackShuffle),
          _settings.readValue(SettingKeys.playbackRepeatMode),
        ]);
        return PlaybackSession(
          tracks: [for (final (track, _) in queue) track],
          originalPositions: [for (final (_, rank) in queue) rankOf[rank]!],
          currentIndex: int.tryParse(values[0] ?? ''),
          position: Duration(milliseconds: int.tryParse(values[1] ?? '') ?? 0),
          shuffle: values[2] == 'true',
          repeatMode: PlaybackRepeat.fromName(values[3]),
        );
      });

  @override
  Future<void> saveQueue(List<Track> tracks, List<int> originalPositions) =>
      guardFailure(
        'Enregistrement de la file impossible',
        () => _playback.replaceQueue([
          for (final track in tracks) track.id,
        ], originalPositions),
      );

  @override
  Future<void> saveState({
    required int? currentIndex,
    required Duration position,
    required bool shuffle,
    required PlaybackRepeat repeatMode,
  }) => guardFailure('Enregistrement de la session impossible', () async {
    await _settings.writeValue(
      SettingKeys.playbackCurrentIndex,
      '${currentIndex ?? ''}',
    );
    await _settings.writeValue(
      SettingKeys.playbackPositionMs,
      '${position.inMilliseconds}',
    );
    await _settings.writeValue(SettingKeys.playbackShuffle, '$shuffle');
    await _settings.writeValue(SettingKeys.playbackRepeatMode, repeatMode.name);
  });
}

@Riverpod(keepAlive: true)
PlaybackSessionRepository playbackSessionRepository(Ref ref) {
  final database = ref.watch(appDatabaseProvider);
  return PlaybackSessionRepositoryImpl(
    database.playbackDao,
    database.settingsDao,
  );
}
