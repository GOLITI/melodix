import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/data/repositories/playlist_repository_impl.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/features/library/ui/widgets/artwork_mosaic.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';
import 'package:melodix/features/playlists/ui/playlist_menu.dart';

/// Écran des playlists (maquette Stitch) : bouton « Nouvelle », playlists
/// système (« Récemment ajoutés », « Récemment écoutés », « Plus
/// écoutés »), puis les playlists par nom.
class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.navPlaylists),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 16, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: () => unawaited(createPlaylist(context)),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.playlistNew),
            ),
          ),
        ],
      ),
      body: AsyncValueView(
        value: ref.watch(playlistsProvider),
        onRetry: () => ref.invalidate(playlistsProvider),
        data: (playlists) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            _PlaylistCard(
              artwork: const ArtworkMosaic(
                paths: [],
                size: 56,
                badge: Icons.schedule,
              ),
              title: l10n.recentlyAdded,
              subtitle: l10n.playlistSystemLabel,
              onTap: () => unawaited(context.push(AppRoutes.recentlyAdded)),
            ),
            _PlaylistCard(
              artwork: const ArtworkMosaic(
                paths: [],
                size: 56,
                badge: Icons.history,
              ),
              title: l10n.recentlyPlayed,
              subtitle: l10n.playlistSystemLabel,
              onTap: () => unawaited(context.push(AppRoutes.recentlyPlayed)),
            ),
            _PlaylistCard(
              artwork: const ArtworkMosaic(
                paths: [],
                size: 56,
                badge: Icons.trending_up,
              ),
              title: l10n.mostPlayed,
              subtitle: l10n.playlistSystemLabel,
              onTap: () => unawaited(context.push(AppRoutes.mostPlayed)),
            ),
            if (playlists.isEmpty)
              StateMessage(
                icon: Icons.queue_music,
                title: l10n.playlistsEmpty,
                body: l10n.playlistsEmptyBody,
              )
            else
              for (final playlist in playlists)
                _PlaylistCard(
                  key: ValueKey(playlist.id),
                  artwork: ArtworkMosaic(
                    paths: playlist.artworkPaths,
                    size: 56,
                  ),
                  title: playlist.name,
                  subtitle:
                      '${l10n.trackCount(playlist.trackCount)} • '
                      '${LibraryFormat.totalDuration(playlist.totalDuration, l10n)}',
                  onTap: () =>
                      unawaited(context.push(AppRoutes.playlist(playlist.id))),
                  onPlay: playlist.trackCount == 0
                      ? null
                      : () => unawaited(_play(context, ref, playlist)),
                  playTooltip: l10n.playlistPlay(playlist.name),
                  menu: PlaylistMenuButton(playlist: playlist),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _play(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      // Lecture directe en base : le provider des entrées n'est pas écouté
      // sur cet écran.
      final entries = await ref
          .read(playlistRepositoryProvider)
          .watchEntries(playlist.id)
          .first;
      await ref.read(playerControllerProvider.notifier).playTracks([
        for (final entry in entries) entry.track,
      ], 0);
    } on Failure {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }
}

/// Carte de playlist (maquette Stitch) : mosaïque, nom, détails, lecture
/// et menu.
class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.artwork,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.onPlay,
    this.playTooltip,
    this.menu,
    super.key,
  });

  final Widget artwork;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onPlay;
  final String? playTooltip;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                artwork,
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onPlay != null)
                  IconButton(
                    tooltip: playTooltip,
                    icon: const Icon(Icons.play_arrow),
                    onPressed: onPlay,
                  ),
                ?menu,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
