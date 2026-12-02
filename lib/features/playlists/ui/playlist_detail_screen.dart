import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/usecases/playlist_usecases.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/artwork_mosaic.dart';
import 'package:melodix/features/library/ui/widgets/collection_hero.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';
import 'package:melodix/features/playlists/ui/playlist_menu.dart';

/// Détail d'une playlist : carte d'en-tête (mosaïque, nombre, durée, « Tout
/// lire », « Aléatoire ») et entrées réorganisables par la poignée. La
/// liste est à hauteur fixe : fluide même avec des centaines de morceaux.
class PlaylistDetailScreen extends ConsumerStatefulWidget {
  const PlaylistDetailScreen({required this.playlistId, super.key});

  final int playlistId;

  @override
  ConsumerState<PlaylistDetailScreen> createState() =>
      _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends ConsumerState<PlaylistDetailScreen> {
  /// Ordre affiché juste après un déplacement, en attendant que la base
  /// réémette les entrées ([_pendingBase] : la liste d'origine).
  List<PlaylistEntry>? _pending;
  List<PlaylistEntry>? _pendingBase;

  void _retry() {
    ref
      ..invalidate(playlistDetailProvider(widget.playlistId))
      ..invalidate(playlistEntriesProvider(widget.playlistId));
  }

  Future<void> _reorder(List<PlaylistEntry> entries, int from, int to) async {
    if (to == from) {
      return;
    }
    setState(() {
      _pendingBase = entries;
      _pending = ReorderPlaylist.moved(entries, from, to);
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(playlistsControllerProvider.notifier)
          .reorder(widget.playlistId, entries, from, to);
    } on Failure {
      if (mounted) {
        setState(() => _pending = _pendingBase = null);
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.playlistError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final playlist = ref.watch(playlistDetailProvider(widget.playlistId));
    final entries = ref.watch(playlistEntriesProvider(widget.playlistId));
    if (playlist.hasError || entries.hasError) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: ErrorStateView(onRetry: _retry),
      );
    }
    if (!playlist.hasValue || !entries.hasValue) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final value = playlist.requireValue;
    if (value == null) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: StateMessage(
          icon: Icons.queue_music,
          title: l10n.playlistNotFound,
        ),
      );
    }
    final stored = entries.requireValue;
    if (_pendingBase != null && !identical(stored, _pendingBase)) {
      // La base a réémis : l'ordre enregistré fait foi.
      _pending = _pendingBase = null;
    }
    final shown = _pending ?? stored;
    final tracks = [for (final entry in shown) entry.track];
    final controller = ref.read(playerControllerProvider.notifier);
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        actions: [
          PlaylistMenuButton(playlist: value, onDeleted: () => context.pop()),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CollectionHero(
              artwork: ArtworkMosaic(paths: value.artworkPaths, size: 96),
              label: l10n.playlistLabel,
              title: value.name,
              details:
                  '${l10n.trackCount(value.trackCount)} • '
                  '${LibraryFormat.totalDuration(value.totalDuration, l10n)}',
              onPlayAll: tracks.isEmpty
                  ? null
                  : () => unawaited(controller.playTracks(tracks, 0)),
              onShuffle: tracks.isEmpty
                  ? null
                  : () => unawaited(controller.playShuffled(tracks)),
            ),
          ),
          if (shown.isEmpty)
            SliverToBoxAdapter(
              child: StateMessage(
                icon: Icons.playlist_add,
                title: l10n.playlistEmpty,
                body: l10n.playlistEmptyBody,
              ),
            )
          else
            SliverReorderableList(
              itemExtent: TrackTile.extent,
              itemCount: shown.length,
              onReorderItem: (from, to) => unawaited(_reorder(shown, from, to)),
              itemBuilder: (context, index) {
                final entry = shown[index];
                return TrackTile(
                  key: ValueKey(entry.position),
                  track: entry.track,
                  isCurrent: entry.track.id == currentId,
                  isPlaying: playing,
                  dragHandle: ReorderableDragStartListener(
                    index: index,
                    child: Semantics(
                      label: l10n.reorderHandle,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Icon(Icons.drag_indicator),
                      ),
                    ),
                  ),
                  onTap: () => unawaited(controller.playTracks(tracks, index)),
                  onShowActions: () => unawaited(
                    showTrackActionsSheet(
                      context,
                      entry.track,
                      origin: TrackActionOrigin(
                        playlistId: widget.playlistId,
                        playlistPosition: entry.position,
                      ),
                    ),
                  ),
                );
              },
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
        ],
      ),
    );
  }
}
