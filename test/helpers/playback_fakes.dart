import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/playback_session_repository.dart';
import 'package:melodix/domain/services/audio_player_port.dart';

/// Moteur audio simulé : aucun son, états pilotés par le test.
final class FakeAudioPlayer implements AudioPlayerPort {
  final StreamController<EngineState> _states = StreamController.broadcast(
    sync: true,
  );
  final StreamController<Duration> _positions = StreamController.broadcast(
    sync: true,
  );

  /// Chemins qui échouent au chargement (fichier absent ou illisible).
  final Set<String> failing = {};
  final List<String> loaded = [];
  Duration trackDuration = const Duration(minutes: 3);
  EngineState state = const EngineState(PlayerPhase.idle, playing: false);
  Duration _position = Duration.zero;

  void _emit(EngineState next) {
    state = next;
    _states.add(next);
  }

  /// Simule l'avancée de la lecture.
  set currentPosition(Duration value) {
    _position = value;
    _positions.add(value);
  }

  /// Simule la fin du morceau courant.
  void complete() =>
      _emit(EngineState(PlayerPhase.completed, playing: state.playing));

  @override
  Stream<EngineState> get stateStream => _states.stream;

  @override
  Stream<Duration> get positionStream => _positions.stream;

  @override
  Duration get position => _position;

  @override
  Future<Duration?> load(
    String filePath, {
    Duration initialPosition = Duration.zero,
  }) async {
    if (failing.contains(filePath)) {
      throw const PlaybackFailure('Fichier audio illisible');
    }
    loaded.add(filePath);
    _position = initialPosition;
    _emit(EngineState(PlayerPhase.ready, playing: state.playing));
    return trackDuration;
  }

  @override
  Future<void> play() async =>
      _emit(const EngineState(PlayerPhase.ready, playing: true));

  @override
  Future<void> pause() async => _emit(EngineState(state.phase, playing: false));

  @override
  Future<void> stop() async {
    _position = Duration.zero;
    _emit(const EngineState(PlayerPhase.idle, playing: false));
  }

  @override
  Future<void> seek(Duration position) async => currentPosition = position;

  /// Volume courant et volumes demandés, dans l'ordre.
  double volume = 1;
  final List<double> volumes = [];

  @override
  Future<void> setVolume(double volume) async {
    this.volume = volume;
    volumes.add(volume);
  }

  @override
  Future<void> dispose() async {
    await _states.close();
    await _positions.close();
  }
}

/// Session de lecture en mémoire.
final class FakePlaybackSessionRepository implements PlaybackSessionRepository {
  PlaybackSession? stored;
  List<Track> savedTracks = const [];

  /// Nombre d'enregistrements de la file.
  int saveQueueCalls = 0;
  List<int> savedPositions = const [];
  int? savedIndex;
  Duration savedPosition = Duration.zero;
  bool savedShuffle = false;
  PlaybackRepeat savedRepeat = PlaybackRepeat.off;
  Failure? error;

  @override
  Future<PlaybackSession?> load() async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return stored;
  }

  @override
  Future<void> saveQueue(
    List<Track> tracks,
    List<int> originalPositions,
  ) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    saveQueueCalls++;
    savedTracks = tracks;
    savedPositions = originalPositions;
  }

  @override
  Future<void> saveState({
    required int? currentIndex,
    required Duration position,
    required bool shuffle,
    required PlaybackRepeat repeatMode,
  }) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    savedIndex = currentIndex;
    savedPosition = position;
    savedShuffle = shuffle;
    savedRepeat = repeatMode;
  }
}
