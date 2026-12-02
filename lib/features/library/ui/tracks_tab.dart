import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/controllers/library_sort_controllers.dart';
import 'package:melodix/features/library/controllers/track_filter_controller.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/alphabet_index.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/library_state_views.dart';
import 'package:melodix/features/library/ui/widgets/list_header.dart';
import 'package:melodix/features/library/ui/widgets/sort_sheet.dart';
import 'package:melodix/features/library/ui/widgets/track_filter_sheet.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Onglet des morceaux : liste paresseuse à hauteur fixe (60 FPS sur de
/// grandes bibliothèques), tri, index alphabétique, tirer pour actualiser.
class TracksTab extends ConsumerStatefulWidget {
  const TracksTab({super.key});

  @override
  ConsumerState<TracksTab> createState() => _TracksTabState();
}

class _TracksTabState extends ConsumerState<TracksTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpTo(int index) {
    final position = _scrollController.position;
    _scrollController.jumpTo(
      math.min(index * TrackTile.extent, position.maxScrollExtent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sort =
        ref.watch(trackSortControllerProvider).value ?? DefaultSorts.tracks;
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    final filter =
        ref.watch(trackFilterControllerProvider).value ?? TrackFilter.none;
    return AsyncValueView(
      value: ref.watch(libraryTracksProvider),
      onRetry: () => ref.invalidate(libraryTracksProvider),
      data: (tracks) => Column(
        children: [
          LibraryListHeader(
            countLabel: l10n.trackCount(tracks.length),
            sortLabel: LibraryFormat.trackSortField(sort.field, l10n),
            ascending: sort.ascending,
            onSort: () => unawaited(
              showSortSheet(
                context,
                current: sort,
                fields: TrackSortField.values,
                label: (field) => LibraryFormat.trackSortField(field, l10n),
                onChanged: (selected) => unawaited(
                  ref
                      .read(trackSortControllerProvider.notifier)
                      .select(selected),
                ),
              ),
            ),
            trailing: const TrackFilterButton(),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref
                  .read(libraryScanControllerProvider.notifier)
                  .scan(ScanMode.incremental),
              child: tracks.isEmpty && !filter.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        StateMessage(
                          icon: Icons.filter_alt_off_outlined,
                          title: l10n.filtersNoMatch,
                          action: FilledButton.tonal(
                            onPressed: () => unawaited(
                              ref
                                  .read(trackFilterControllerProvider.notifier)
                                  .apply(TrackFilter.none),
                            ),
                            child: Text(l10n.filtersReset),
                          ),
                        ),
                      ],
                    )
                  : tracks.isEmpty
                  ? const EmptyLibraryView()
                  : AlphabetIndexOverlay(
                      enabled: _indexedFields.contains(sort.field),
                      labels: [for (final track in tracks) _label(track, sort)],
                      onJumpTo: _jumpTo,
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemExtent: TrackTile.extent,
                        itemCount: tracks.length,
                        itemBuilder: (context, index) {
                          final track = tracks[index];
                          return TrackTile(
                            key: ValueKey(track.id),
                            track: track,
                            isCurrent: track.id == currentId,
                            isPlaying: playing,
                            onTap: () => unawaited(
                              ref
                                  .read(playerControllerProvider.notifier)
                                  .playTracks(tracks, index),
                            ),
                            onShowActions: () => unawaited(
                              showTrackActionsSheet(context, track),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  static const Set<TrackSortField> _indexedFields = {
    TrackSortField.title,
    TrackSortField.artist,
    TrackSortField.album,
  };

  static String _label(Track track, LibrarySort<TrackSortField> sort) =>
      switch (sort.field) {
        TrackSortField.artist => track.artistName,
        TrackSortField.album => track.albumTitle,
        _ => track.title,
      };
}
