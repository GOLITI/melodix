import 'package:melodix/data/audio/audio_handler_provider.dart';
import 'package:melodix/data/audio/melodix_audio_handler.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'player_controller.g.dart';

/// ViewModel du lecteur : l'unique état de lecture de l'application, lu par
/// Now Playing, le mini lecteur et les listes, et les commandes associées.
@Riverpod(keepAlive: true)
class PlayerController extends _$PlayerController {
  @override
  Stream<PlaybackInfo> build() async* {
    final handler = await ref.watch(audioHandlerProvider.future);
    yield* handler.infoStream;
  }

  Future<MelodixAudioHandler> get _handler =>
      ref.read(audioHandlerProvider.future);

  /// Remplace la file par [tracks] (la liste affichée) et lit [index].
  Future<void> playTracks(List<Track> tracks, int index) async =>
      (await _handler).playTracks(tracks, startIndex: index);

  /// Lit [tracks] en mode aléatoire.
  Future<void> playShuffled(List<Track> tracks) async =>
      (await _handler).playShuffled(tracks);

  Future<void> togglePlayPause() async => (await _handler).togglePlayPause();

  Future<void> next() async => (await _handler).skipToNext();

  Future<void> previous() async => (await _handler).skipToPrevious();

  Future<void> seek(Duration position) async => (await _handler).seek(position);

  Future<void> toggleShuffle() async {
    final shuffle = state.value?.shuffle ?? false;
    await (await _handler).setShuffle(!shuffle);
  }

  /// Désactivée → toute la file → un morceau → désactivée.
  Future<void> cycleRepeat() async {
    final mode = state.value?.repeatMode ?? PlaybackRepeat.off;
    await (await _handler).setRepeat(mode.next);
  }

  Future<void> playNext(Track track) async =>
      (await _handler).playNext([track]);

  Future<void> addToEnd(Track track) async =>
      (await _handler).addToEnd([track]);
}

/// Position du morceau courant (diffusée à part : elle change en continu).
@riverpod
Stream<Duration> playbackPosition(Ref ref) async* {
  final handler = await ref.watch(audioHandlerProvider.future);
  yield* handler.positionStream;
}

/// Morceaux sautés car absents ou illisibles (message à l'utilisateur).
@riverpod
Stream<Track> skippedTrack(Ref ref) async* {
  final handler = await ref.watch(audioHandlerProvider.future);
  yield* handler.skippedTracks;
}

/// Vrai pendant la lecture (anime l'indicateur du morceau courant).
@riverpod
bool isPlaying(Ref ref) =>
    ref.watch(playerControllerProvider).value?.isPlaying ?? false;

/// Identifiant du morceau en cours, pour le mettre en évidence dans les
/// listes. Riverpod ne notifie les listes que si cet identifiant change.
@riverpod
int? currentTrackId(Ref ref) =>
    ref.watch(playerControllerProvider).value?.currentTrack?.id;
