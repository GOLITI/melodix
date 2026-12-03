import 'package:melodix/features/audio_effects/ui/audio_effects_track_actions.dart';
import 'package:melodix/features/favorites/ui/favorite_track_actions.dart';
import 'package:melodix/features/library/ui/track_actions/library_track_actions.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/playback/ui/playback_track_actions.dart';
import 'package:melodix/features/playlists/ui/playlist_track_actions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'track_action_registry.g.dart';

/// Registre des actions de morceau, triées par [TrackAction.order].
///
/// Pour ajouter des actions, une fonctionnalité expose un provider
/// `List<TrackAction>` et l'ajoute à la liste ci-dessous.
@Riverpod(keepAlive: true)
List<TrackAction> trackActions(Ref ref) => [
  ...ref.watch(playbackTrackActionsProvider),
  ...ref.watch(audioEffectsTrackActionsProvider),
  ...ref.watch(favoriteTrackActionsProvider),
  ...ref.watch(playlistTrackActionsProvider),
  ...ref.watch(libraryTrackActionsProvider),
]..sort((a, b) => a.order.compareTo(b.order));
