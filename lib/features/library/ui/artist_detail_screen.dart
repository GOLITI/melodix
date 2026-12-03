import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/album_card.dart';
import 'package:melodix/features/library/ui/widgets/artist_avatar.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/queue/ui/collection_queue_menu.dart';

/// Détail d'un artiste : carrousel de ses albums puis tous ses morceaux.
class ArtistDetailScreen extends ConsumerWidget {
  const ArtistDetailScreen({required this.artistId, super.key});

  final int artistId;

  static const double _albumWidth = 140;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final artist = ref.watch(artistDetailProvider(artistId));
    final albums = ref.watch(artistAlbumsProvider(artistId));
    final tracks = ref.watch(artistTracksProvider(artistId));
    final values = [artist, albums, tracks];
    if (values.any((value) => value.hasError)) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: ErrorStateView(
          onRetry: () => ref
            ..invalidate(artistDetailProvider(artistId))
            ..invalidate(artistAlbumsProvider(artistId))
            ..invalidate(artistTracksProvider(artistId)),
        ),
      );
    }
    if (values.any((value) => !value.hasValue)) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final value = artist.requireValue;
    if (value == null) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: StateMessage(
          icon: Icons.person_outline,
          title: l10n.artistNotFound,
        ),
      );
    }
    final trackList = tracks.requireValue;
    final origin = TrackActionOrigin(artistId: artistId);
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            leading: const AppBackButton(),
            title: Text(LibraryFormat.artist(value.name, l10n)),
            actions: [CollectionQueueMenu(tracks: trackList)],
          ),
          SliverToBoxAdapter(child: _ArtistHeader(artist: value)),
          SliverToBoxAdapter(child: _Section(title: l10n.libraryTabAlbums)),
          SliverToBoxAdapter(
            child: _AlbumCarousel(albums: albums.requireValue),
          ),
          SliverToBoxAdapter(child: _Section(title: l10n.libraryTabTracks)),
          SliverFixedExtentList.builder(
            itemExtent: TrackTile.extent,
            itemCount: trackList.length,
            itemBuilder: (context, index) {
              final track = trackList[index];
              return TrackTile(
                key: ValueKey(track.id),
                track: track,
                isCurrent: track.id == currentId,
                isPlaying: playing,
                onTap: () => unawaited(
                  ref
                      .read(playerControllerProvider.notifier)
                      .playTracks(trackList, index),
                ),
                subtitle: LibraryFormat.album(track.albumTitle, l10n),
                onShowActions: () => unawaited(
                  showTrackActionsSheet(context, track, origin: origin),
                ),
              );
            },
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }
}

class _ArtistHeader extends StatelessWidget {
  const _ArtistHeader({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          ArtistAvatar(artist: artist, size: 88),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              '${l10n.albumCount(artist.albumCount)}\n'
              '${l10n.trackCount(artist.trackCount)}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

class _AlbumCarousel extends StatelessWidget {
  const _AlbumCarousel({required this.albums});

  final List<Album> albums;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: ArtistDetailScreen._albumWidth + AlbumCard.textHeightOf(context),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: albums.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final album = albums[index];
        return SizedBox(
          width: ArtistDetailScreen._albumWidth,
          child: AlbumCard(
            album: album,
            showYearInsteadOfArtist: true,
            onTap: () => unawaited(context.push(AppRoutes.album(album.id))),
          ),
        );
      },
    ),
  );
}
