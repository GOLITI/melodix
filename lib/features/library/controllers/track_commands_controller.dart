import 'package:melodix/data/datasources/system/file_deletion_impl.dart';
import 'package:melodix/data/datasources/system/file_share_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/usecases/track_batch_actions.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'track_commands_controller.g.dart';

/// Morceaux masqués (écran « Morceaux masqués »).
@riverpod
Stream<List<Track>> hiddenTracks(Ref ref) =>
    ref.watch(libraryRepositoryProvider).watchHiddenTracks();

/// Masquage, partage et suppression de morceaux. Une opération qui échoue lève sa
/// `Failure` à l'appelant, qui l'affiche.
@Riverpod(keepAlive: true)
class TrackCommands extends _$TrackCommands {
  @override
  void build() {}

  HideTracks get _hide => HideTracks(ref.read(libraryRepositoryProvider));

  Future<void> hide(List<Track> tracks) =>
      _hide([for (final track in tracks) track.id]);

  /// Annule [hide].
  Future<void> unhide(List<Track> tracks) =>
      _hide.undo([for (final track in tracks) track.id]);

  /// Supprime définitivement les fichiers de [tracks] (après la
  /// confirmation du système) et les retire de la file. Retourne faux si la
  /// suppression a été refusée.
  Future<bool> delete(List<Track> tracks) async {
    final deleted = await DeleteTracks(
      ref.read(fileDeletionProvider),
      ref.read(libraryRepositoryProvider),
    )([for (final track in tracks) track.filePath]);
    if (deleted) {
      await ref.read(playerControllerProvider.notifier).removeTracks({
        for (final track in tracks) track.id,
      });
    }
    return deleted;
  }

  Future<void> share(Track track) =>
      ref.read(fileShareProvider).shareFile(track.filePath, title: track.title);
}
