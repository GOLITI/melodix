import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/queue/ui/collection_queue_menu.dart';

/// Détail d'un album : grande pochette, informations, pistes groupées par
/// disque. Le titre n'apparaît dans la barre qu'une fois la pochette
/// défilée, pour ne pas le répéter.
class AlbumDetailScreen extends ConsumerStatefulWidget {
  const AlbumDetailScreen({required this.albumId, super.key});

  final int albumId;

  @override
  ConsumerState<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends ConsumerState<AlbumDetailScreen> {
  static const double _expandedHeight = 320;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(
      () => _collapsed.value =
          _scrollController.offset > _expandedHeight - kToolbarHeight - 24,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _collapsed.dispose();
    super.dispose();
  }

  void _retry() {
    ref
      ..invalidate(albumDetailProvider(widget.albumId))
      ..invalidate(albumTracksProvider(widget.albumId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final album = ref.watch(albumDetailProvider(widget.albumId));
    final tracks = ref.watch(albumTracksProvider(widget.albumId));
    if (album.hasError || tracks.hasError) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: ErrorStateView(onRetry: _retry),
      );
    }
    if (!album.hasValue || !tracks.hasValue) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final value = album.requireValue;
    if (value == null) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: StateMessage(
          icon: Icons.album_outlined,
          title: l10n.albumNotFound,
        ),
      );
    }
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            leading: const AppBackButton(),
            actions: [CollectionQueueMenu(tracks: tracks.requireValue)],
            pinned: true,
            expandedHeight: _expandedHeight,
            title: ValueListenableBuilder(
              valueListenable: _collapsed,
              builder: (context, collapsed, child) => AnimatedOpacity(
                opacity: collapsed ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: child,
              ),
              child: Text(LibraryFormat.album(value.title, l10n)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    48,
                    kToolbarHeight,
                    48,
                    16,
                  ),
                  child: Center(
                    child: Artwork(
                      path: value.artworkPath,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      placeholderIcon: Icons.album,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _AlbumHeader(album: value, tracks: tracks.requireValue),
          ),
          SliverList.list(
            children: _trackRows(context, value, tracks.requireValue),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  List<Widget> _trackRows(
    BuildContext context,
    Album album,
    List<Track> tracks,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showDiscs =
        tracks.map((track) => track.discNumber ?? 1).toSet().length > 1;
    final origin = TrackActionOrigin(albumId: album.id);
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    final rows = <Widget>[];
    int? currentDisc;
    for (final (index, track) in tracks.indexed) {
      final disc = track.discNumber ?? 1;
      if (showDiscs && disc != currentDisc) {
        currentDisc = disc;
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
            child: Semantics(
              header: true,
              child: Text(
                l10n.discNumber(disc),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        );
      }
      rows.add(
        TrackTile(
          key: ValueKey(track.id),
          track: track,
          isCurrent: track.id == currentId,
          isPlaying: playing,
          onTap: () => unawaited(
            ref
                .read(playerControllerProvider.notifier)
                .playTracks(tracks, index),
          ),
          leading: SizedBox(
            width: 40,
            child: Center(
              child: Text(
                track.trackNumber?.toString().padLeft(2, '0') ?? '–',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: LibraryFormat.tabularFigures,
                ),
              ),
            ),
          ),
          subtitle: [
            track.format,
            if (track.bitrateKbps case final kbps?) l10n.bitrateValue(kbps),
            if (track.artistName != album.artistName)
              LibraryFormat.artist(track.artistName, l10n),
          ].join(' · '),
          onShowActions: () =>
              unawaited(showTrackActionsSheet(context, track, origin: origin)),
        ),
      );
    }
    return rows;
  }
}

class _AlbumHeader extends StatelessWidget {
  const _AlbumHeader({required this.album, required this.tracks});

  final Album album;
  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final genre = tracks.map((track) => track.genre).nonNulls.firstOrNull;
    final details = [
      if (album.year case final year?) '$year',
      ?genre,
      l10n.trackCount(album.trackCount),
      LibraryFormat.totalDuration(album.totalDuration, l10n),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        children: [
          Text(
            LibraryFormat.album(album.title, l10n),
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () =>
                unawaited(context.push(AppRoutes.artist(album.artistId))),
            child: Text(
              LibraryFormat.artist(album.artistName, l10n),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            details,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
