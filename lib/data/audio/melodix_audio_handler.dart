import 'dart:async';

import 'package:audio_service/audio_service.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/history_repository.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:melodix/domain/repositories/playback_session_repository.dart';
import 'package:melodix/domain/services/audio_player_port.dart';
import 'package:melodix/domain/services/listen_tracker.dart';
import 'package:melodix/domain/services/queue_manager.dart';
import 'package:melodix/domain/services/sleep_timer.dart';

/// Pont entre le système (notification, écran verrouillé, boutons des
/// écouteurs et du Bluetooth), la file ([QueueManager]) et le moteur audio.
///
/// Source de vérité unique de la lecture : [infoStream] alimente
/// l'interface, `playbackState` et `mediaItem` alimentent le système.
/// Les commandes sont exécutées l'une après l'autre : des appuis rapides
/// répétés ne peuvent pas se chevaucher.
///
/// Chaque écoute comptée ([ListenTracker]) est enregistrée dans
/// l'historique ; une écriture en échec n'interrompt jamais la lecture.
///
/// Le minuteur de sommeil ([SleepTimer]) vit ici, dans le service de
/// lecture : il continue en arrière-plan et écran éteint.
class MelodixAudioHandler extends BaseAudioHandler {
  MelodixAudioHandler({
    required this._player,
    required this._queue,
    required this._session,
    required this._library,
    required this._history,
    DateTime Function() clock = DateTime.now,
  }) {
    _listens = ListenTracker(onEvent: _onListen, clock: clock);
    _sleep = SleepTimer(clock: clock);
    _subscriptions
      ..add(_player.stateStream.listen(_onEngineState))
      ..add(_player.positionStream.listen(_onPosition));
  }

  /// Écart de position au-delà duquel la session est réenregistrée.
  static const Duration saveInterval = Duration(seconds: 5);

  /// Intervalle de vérification du minuteur de sommeil (échéance, volume).
  static const Duration sleepTick = Duration(milliseconds: 250);

  final AudioPlayerPort _player;
  final QueueManager _queue;
  final PlaybackSessionRepository _session;
  final LibraryRepository _library;
  final HistoryRepository _history;
  late final ListenTracker _listens;
  late final SleepTimer _sleep;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  final StreamController<PlaybackInfo> _infoChanges =
      StreamController.broadcast();
  final StreamController<Track> _skipped = StreamController.broadcast();
  final StreamController<SleepTimerStatus> _sleepChanges =
      StreamController.broadcast();

  PlaybackInfo _info = PlaybackInfo.empty;
  EngineState _engine = const EngineState(PlayerPhase.idle, playing: false);
  Duration _lastSavedPosition = Duration.zero;
  Future<void> _pending = Future.value();
  Future<void> _historyWrites = Future.value();
  int? _listenEntryId;
  bool _loading = false;
  Timer? _sleepTicker;
  SleepTimerStatus _sleepStatus = const SleepTimerOff();
  double _volume = 1;

  PlaybackInfo get info => _info;

  /// État courant puis chacun de ses changements.
  Stream<PlaybackInfo> get infoStream => Stream.multi((controller) {
    controller.add(_info);
    final subscription = _infoChanges.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  Stream<Duration> get positionStream => _player.positionStream;

  Duration get position => _player.position;

  /// Morceaux sautés car absents ou illisibles.
  Stream<Track> get skippedTracks => _skipped.stream;

  SleepTimerStatus get sleepTimer => _sleepStatus;

  /// État courant du minuteur de sommeil puis chacun de ses changements
  /// (le temps restant change chaque seconde).
  Stream<SleepTimerStatus> get sleepTimerStream => Stream.multi((controller) {
    controller.add(_sleepStatus);
    final subscription = _sleepChanges.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  /// Se termine quand les écritures d'historique en cours sont faites.
  Future<void> get historyWrites => _historyWrites;

  // ------------------------------------------------------------- Commandes

  /// Remplace la file par [tracks] et lit [startIndex].
  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) =>
      _serial(() async {
        _queue.replace(tracks, startIndex: startIndex);
        await _saveQueue();
        await _loadCurrent(autoplay: true);
      });

  /// Remplace la file par [tracks] en mode aléatoire et lit le premier
  /// morceau tiré.
  Future<void> playShuffled(List<Track> tracks) => _serial(() async {
    _queue.replaceShuffled(tracks);
    await _saveQueue();
    await _saveState();
    await _loadCurrent(autoplay: true);
  });

  /// Insère [tracks] après le morceau courant.
  Future<void> playNext(List<Track> tracks) =>
      _serial(() => _insert(() => _queue.playNext(tracks)));

  /// Ajoute [tracks] à la fin de la file.
  Future<void> addToEnd(List<Track> tracks) =>
      _serial(() => _insert(() => _queue.addToEnd(tracks)));

  Future<void> _insert(void Function() change) async {
    final wasEmpty = _queue.isEmpty;
    change();
    await _saveQueue();
    if (wasEmpty) {
      await _loadCurrent(autoplay: true);
    } else {
      _publish();
    }
  }

  @override
  Future<void> play() => _serial(() async {
    if (_queue.isEmpty) {
      return;
    }
    if (_engine.phase == PlayerPhase.idle) {
      await _loadCurrent(autoplay: true, position: _player.position);
      return;
    }
    if (_engine.phase == PlayerPhase.completed) {
      _startListen();
      await _player.seek(Duration.zero);
    }
    await _player.play();
  });

  @override
  Future<void> pause() => _serial(() async {
    await _player.pause();
    await _saveState();
  });

  /// Lecture ou pause selon l'état courant.
  Future<void> togglePlayPause() => _info.isPlaying ? pause() : play();

  @override
  Future<void> stop() => _serial(() async {
    _listens.finish();
    await _player.stop();
    await _saveState();
    _publish(status: PlaybackStatus.idle);
    await super.stop();
  });

  @override
  Future<void> seek(Duration position) => _serial(() async {
    await _player.seek(position);
    await _saveState();
  });

  @override
  Future<void> skipToNext() => _serial(() async {
    if (_queue.next()) {
      await _loadCurrent(autoplay: _engine.playing);
    }
  });

  @override
  Future<void> skipToPrevious() => _serial(() async {
    if (_queue.previous(_player.position)) {
      await _loadCurrent(autoplay: _engine.playing);
    } else {
      // Retour au début du morceau : nouvelle écoute.
      _startListen();
      await _player.seek(Duration.zero);
    }
  });

  @override
  Future<void> skipToQueueItem(int index) => _serial(() async {
    if (index < 0 || index >= _queue.tracks.length) {
      return;
    }
    _queue.skipTo(index);
    await _loadCurrent(autoplay: true);
  });

  // ------------------------------------------------------ Édition de la file
  //
  // Le morceau courant n'est jamais rechargé : la lecture continue sans
  // interruption. L'état est publié avant l'enregistrement, pour un écran
  // de file réactif.

  /// Retire le morceau en position [index]. Le morceau courant ne peut pas
  /// être retiré.
  @override
  Future<void> removeQueueItemAt(int index) => _serial(() async {
    if (index < 0 ||
        index >= _queue.tracks.length ||
        index == _queue.currentIndex) {
      return;
    }
    _queue.removeAt(index);
    await _commitQueue();
  });

  /// Déplace le morceau en position [from] vers [to].
  Future<void> moveQueueItem(int from, int to) => _serial(() async {
    final length = _queue.tracks.length;
    if (from == to || from < 0 || to < 0 || from >= length || to >= length) {
      return;
    }
    _queue.move(from, to);
    await _commitQueue();
  });

  /// Réinsère [track] en position [index] (annulation d'une suppression).
  Future<void> insertQueueTrack(int index, Track track) => _serial(() async {
    final wasEmpty = _queue.isEmpty;
    _queue.insertAt(index.clamp(0, _queue.tracks.length), track);
    if (wasEmpty) {
      await _saveQueue();
      await _loadCurrent(autoplay: false);
      return;
    }
    await _commitQueue();
  });

  /// Retire de la file les morceaux supprimés ([trackIds]). Si le morceau
  /// courant en fait partie, le suivant est chargé (ou la lecture s'arrête).
  Future<void> removeTracks(Set<int> trackIds) => _serial(() async {
    if (!_queue.removeTracks(trackIds)) {
      await _commitQueue();
      return;
    }
    _listens.finish();
    await _saveQueue();
    if (_queue.isEmpty) {
      await _player.stop();
      _publish(status: PlaybackStatus.idle);
      await _saveState();
      return;
    }
    await _loadCurrent(autoplay: _engine.playing);
  });

  /// Retire les morceaux après le morceau courant.
  Future<void> clearUpcoming() => _serial(() async {
    _queue.clearUpcoming();
    await _commitQueue();
  });

  Future<void> _commitQueue() async {
    _publish();
    await _saveQueue();
    await _saveState();
  }

  Future<void> setShuffle(bool enabled) => _serial(() async {
    _queue.setShuffle(enabled);
    await _saveQueue();
    await _saveState();
    _publish();
  });

  Future<void> setRepeat(PlaybackRepeat mode) => _serial(() async {
    _queue.repeatMode = mode;
    await _saveState();
    _publish();
  });

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) =>
      setShuffle(shuffleMode != AudioServiceShuffleMode.none);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) =>
      setRepeat(switch (repeatMode) {
        AudioServiceRepeatMode.none => PlaybackRepeat.off,
        AudioServiceRepeatMode.one => PlaybackRepeat.one,
        AudioServiceRepeatMode.all ||
        AudioServiceRepeatMode.group => PlaybackRepeat.all,
      });

  // -------------------------------------------------- Minuteur de sommeil

  /// Met la lecture en pause dans [duration], après une baisse progressive
  /// du volume. Remplace le minuteur en cours.
  Future<void> startSleepTimer(Duration duration) => _serial(() async {
    _sleep.start(duration);
    await _startSleepTicker();
  });

  /// Met la lecture en pause à la fin du morceau en cours.
  Future<void> startSleepTimerAtEndOfTrack() => _serial(() async {
    _sleep.startEndOfTrack();
    await _startSleepTicker();
  });

  /// Annule le minuteur ; le volume est rétabli.
  Future<void> cancelSleepTimer() => _serial(_endSleepTimer);

  Future<void> _startSleepTicker() async {
    _sleepTicker ??= Timer.periodic(sleepTick, (_) => _onSleepTick());
    await _applySleepVolume();
    _publishSleep();
  }

  Future<void> _endSleepTimer() async {
    _sleep.cancel();
    _sleepTicker?.cancel();
    _sleepTicker = null;
    await _setVolume(1);
    _publishSleep();
  }

  void _onSleepTick() {
    if (_sleep.isDue) {
      _sleepTicker?.cancel();
      _sleepTicker = null;
      unawaited(_serial(_onSleepTimerDue));
      return;
    }
    unawaited(_applySleepVolume());
    _publishSleep();
  }

  Future<void> _onSleepTimerDue() async {
    // Annulé ou relancé entre-temps : rien à faire.
    if (!_sleep.isDue) {
      return;
    }
    await _player.pause();
    await _saveState();
    await _endSleepTimer();
  }

  Future<void> _applySleepVolume() {
    final duration = _info.duration;
    return _setVolume(
      _sleep.volume(
        trackRemaining: duration == null ? null : duration - _player.position,
      ),
    );
  }

  Future<void> _setVolume(double volume) async {
    if (volume == _volume) {
      return;
    }
    _volume = volume;
    await _player.setVolume(volume);
  }

  void _publishSleep() {
    final status = _sleep.status;
    if (status == _sleepStatus) {
      return;
    }
    _sleepStatus = status;
    _sleepChanges.add(status);
  }

  /// Restaure la session enregistrée, en pause, à la position enregistrée.
  Future<void> restoreSession() => _serial(() async {
    final PlaybackSession? session;
    try {
      session = await _session.load();
    } on Failure catch (failure) {
      appLogger.w('Session de lecture non restaurée', error: failure);
      return;
    }
    if (session == null) {
      return;
    }
    _queue.restore(
      tracks: session.tracks,
      originalPositions: session.originalPositions,
      currentIndex: session.currentIndex,
      shuffle: session.shuffle,
      repeatMode: session.repeatMode,
    );
    await _loadCurrent(autoplay: false, position: session.position);
  });

  Future<void> dispose() async {
    _sleepTicker?.cancel();
    _listens.finish();
    await _historyWrites;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
    await _infoChanges.close();
    await _skipped.close();
    await _sleepChanges.close();
  }

  // --------------------------------------------------------------- Interne

  /// Exécute [action] après les commandes précédentes. Une erreur
  /// imprévue est journalisée sans bloquer les commandes suivantes.
  Future<void> _serial(Future<void> Function() action) {
    final next = _pending.then((_) => action());
    _pending = next.catchError((Object error, StackTrace stackTrace) {
      appLogger.e(
        'Commande de lecture en échec',
        error: error.runtimeType,
        stackTrace: stackTrace,
      );
    });
    return _pending;
  }

  /// Charge le morceau courant. Un fichier absent ou illisible est marqué
  /// indisponible, signalé puis sauté.
  Future<void> _loadCurrent({
    required bool autoplay,
    Duration position = Duration.zero,
  }) async {
    var startAt = position;
    for (var attempt = 0; attempt < _queue.tracks.length; attempt++) {
      final track = _queue.current;
      if (track == null) {
        break;
      }
      _loading = true;
      _listens.start(track.id, track.duration);
      _publish(status: PlaybackStatus.loading, duration: track.duration);
      mediaItem.add(_mediaItem(track));
      try {
        final duration = await _player.load(
          track.filePath,
          initialPosition: startAt,
        );
        _loading = false;
        _lastSavedPosition = startAt;
        _publish(
          status: autoplay ? PlaybackStatus.playing : PlaybackStatus.paused,
          duration: duration ?? track.duration,
        );
        if (autoplay) {
          await _player.play();
        }
        await _saveState();
        return;
      } on PlaybackFailure {
        _loading = false;
        _skipped.add(track);
        await _markUnavailable(track);
        startAt = Duration.zero;
        if (!_queue.next()) {
          break;
        }
      }
    }
    _loading = false;
    _listens.finish();
    await _player.stop();
    _publish(status: PlaybackStatus.idle);
  }

  void _onEngineState(EngineState state) {
    _engine = state;
    _listens.setPlaying(
      playing: state.playing && state.phase == PlayerPhase.ready,
    );
    if (_loading) {
      return;
    }
    // Fin de morceau en cours de lecture : enchaînement. Le moteur reste
    // « terminé » après la pause de fin de file : cet état-là ne doit pas
    // relancer l'enchaînement (sinon boucle infinie).
    if (state.phase == PlayerPhase.completed && state.playing) {
      unawaited(_serial(_onCompleted));
      return;
    }
    _publish(
      status: switch (state.phase) {
        PlayerPhase.idle =>
          _queue.isEmpty ? PlaybackStatus.idle : PlaybackStatus.paused,
        PlayerPhase.loading => PlaybackStatus.loading,
        PlayerPhase.ready =>
          state.playing ? PlaybackStatus.playing : PlaybackStatus.paused,
        PlayerPhase.completed => PlaybackStatus.completed,
      },
    );
  }

  Future<void> _onCompleted() async {
    if (_engine.phase != PlayerPhase.completed || !_engine.playing) {
      return;
    }
    _listens.finish(completed: true);
    // Minuteur « fin du morceau » : le morceau suivant est chargé en pause.
    final stopHere = _sleep.isEndOfTrack;
    if (stopHere) {
      await _player.pause();
    }
    if (_queue.next(userInitiated: false)) {
      await _loadCurrent(autoplay: !stopHere);
    } else {
      await _player.pause();
      _publish(status: PlaybackStatus.completed);
      await _saveState();
    }
    if (stopHere) {
      await _endSleepTimer();
    }
  }

  void _onPosition(Duration position) {
    _listens.tick();
    if ((position - _lastSavedPosition).abs() >= saveInterval) {
      _lastSavedPosition = position;
      unawaited(_saveState());
    }
  }

  /// Nouvelle écoute du morceau courant, relancé depuis le début.
  void _startListen() {
    final track = _queue.current;
    if (track != null) {
      _listens.start(track.id, _info.duration ?? track.duration);
    }
  }

  /// Écrit les écoutes dans l'ordre où elles surviennent.
  void _onListen(ListenEvent event) {
    _historyWrites = _historyWrites.then((_) => _writeListen(event));
  }

  Future<void> _writeListen(ListenEvent event) async {
    try {
      switch (event) {
        case ListenQualified():
          _listenEntryId = await _history.record(
            ListenRecord(
              trackId: event.trackId,
              playedAt: event.startedAt,
              listened: event.listened,
            ),
          );
        case ListenFinished():
          final entryId = _listenEntryId;
          _listenEntryId = null;
          if (entryId != null) {
            await _history.updateListen(
              entryId,
              listened: event.listened,
              completed: event.completed,
            );
          }
      }
    } on Failure catch (failure) {
      appLogger.w('Écoute non enregistrée', error: failure);
    }
  }

  Future<void> _markUnavailable(Track track) async {
    try {
      await _library.markUnavailable([track.filePath]);
    } on Failure catch (failure) {
      appLogger.w('Morceau non marqué indisponible', error: failure);
    }
  }

  Future<void> _saveQueue() async {
    try {
      await _session.saveQueue(_queue.tracks, _queue.originalPositions);
    } on Failure catch (failure) {
      appLogger.w('File de lecture non enregistrée', error: failure);
    }
  }

  Future<void> _saveState() async {
    try {
      await _session.saveState(
        currentIndex: _queue.currentIndex,
        position: _player.position,
        shuffle: _queue.shuffle,
        repeatMode: _queue.repeatMode,
      );
    } on Failure catch (failure) {
      appLogger.w('Session de lecture non enregistrée', error: failure);
    }
  }

  /// Publie l'état vers l'interface et vers le système.
  void _publish({PlaybackStatus? status, Duration? duration}) {
    final tracks = _queue.tracks;
    final queueChanged = !_sameIds(tracks, _info.queue);
    final next = PlaybackInfo(
      status: status ?? _info.status,
      queue: queueChanged ? tracks : _info.queue,
      entryIds: _queue.entryIds,
      currentIndex: _queue.currentIndex,
      duration: duration ?? _info.duration,
      shuffle: _queue.shuffle,
      repeatMode: _queue.repeatMode,
    );
    if (queueChanged) {
      queue.add([for (final track in tracks) _mediaItem(track)]);
    }
    if (next == _info) {
      return;
    }
    _info = next;
    _infoChanges.add(next);
    playbackState.add(_systemState(next));
  }

  PlaybackState _systemState(PlaybackInfo info) => PlaybackState(
    controls: [
      MediaControl.skipToPrevious,
      if (info.isPlaying) MediaControl.pause else MediaControl.play,
      MediaControl.skipToNext,
    ],
    systemActions: const {
      MediaAction.seek,
      MediaAction.seekForward,
      MediaAction.seekBackward,
    },
    androidCompactActionIndices: const [0, 1, 2],
    processingState: switch (info.status) {
      PlaybackStatus.idle => AudioProcessingState.idle,
      PlaybackStatus.loading => AudioProcessingState.loading,
      PlaybackStatus.playing ||
      PlaybackStatus.paused => AudioProcessingState.ready,
      PlaybackStatus.completed => AudioProcessingState.completed,
    },
    playing: info.isPlaying,
    updatePosition: _player.position,
    queueIndex: info.currentIndex,
    shuffleMode: info.shuffle
        ? AudioServiceShuffleMode.all
        : AudioServiceShuffleMode.none,
    repeatMode: switch (info.repeatMode) {
      PlaybackRepeat.off => AudioServiceRepeatMode.none,
      PlaybackRepeat.all => AudioServiceRepeatMode.all,
      PlaybackRepeat.one => AudioServiceRepeatMode.one,
    },
  );

  static MediaItem _mediaItem(Track track) => MediaItem(
    id: '${track.id}',
    title: track.title,
    artist: track.artistName.isEmpty ? null : track.artistName,
    album: track.albumTitle.isEmpty ? null : track.albumTitle,
    duration: track.duration,
    artUri: track.artworkPath == null ? null : Uri.file(track.artworkPath!),
  );

  static bool _sameIds(List<Track> a, List<Track> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var index = 0; index < a.length; index++) {
      if (a[index].id != b[index].id) {
        return false;
      }
    }
    return true;
  }
}
