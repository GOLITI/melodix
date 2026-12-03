import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/services/audio_player_port.dart';

/// [AudioPlayerPort] fondé sur `just_audio`.
///
/// `just_audio` gère aussi la session audio : pause au débranchement du
/// casque, pause puis reprise lors d'un appel, baisse de volume temporaire.
///
/// [androidEffects] (égaliseur) sont branchés sur la sortie audio.
final class JustAudioPlayer implements AudioPlayerPort {
  JustAudioPlayer({List<AndroidAudioEffect> androidEffects = const []})
    : _player = AudioPlayer(
        audioPipeline: AudioPipeline(androidAudioEffects: androidEffects),
      );

  final AudioPlayer _player;

  @override
  Stream<EngineState> get stateStream => _player.playerStateStream
      .map(
        (state) => EngineState(switch (state.processingState) {
          ProcessingState.idle => PlayerPhase.idle,
          ProcessingState.loading ||
          ProcessingState.buffering => PlayerPhase.loading,
          ProcessingState.ready => PlayerPhase.ready,
          ProcessingState.completed => PlayerPhase.completed,
        }, playing: state.playing),
      )
      .distinct();

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Duration get position => _player.position;

  @override
  Future<Duration?> load(
    String filePath, {
    Duration initialPosition = Duration.zero,
  }) => guardFailure('Fichier audio illisible', () async {
    if (!File(filePath).existsSync()) {
      throw const PlaybackFailure('Fichier audio introuvable');
    }
    return _player.setFilePath(filePath, initialPosition: initialPosition);
  }, toFailure: PlaybackFailure.new);

  @override
  Future<void> play() async {
    // Le Future de just_audio ne se termine qu'à la pause ou en fin de
    // morceau : il n'est pas attendu.
    unawaited(
      _player.play().catchError(
        (Object error) =>
            appLogger.w('Lecture interrompue (${error.runtimeType})'),
      ),
    );
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> dispose() => _player.dispose();
}

/// Session audio de type musique (focus audio, interruptions).
Future<void> configureMusicSession() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
}
