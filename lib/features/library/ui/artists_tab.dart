import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/controllers/library_sort_controllers.dart';
import 'package:melodix/features/library/ui/widgets/alphabet_index.dart';
import 'package:melodix/features/library/ui/widgets/artist_avatar.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/library_state_views.dart';
import 'package:melodix/features/library/ui/widgets/list_header.dart';
import 'package:melodix/features/library/ui/widgets/sort_sheet.dart';

/// Onglet des artistes.
class ArtistsTab extends ConsumerStatefulWidget {
  const ArtistsTab({super.key});

  @override
  ConsumerState<ArtistsTab> createState() => _ArtistsTabState();
}

class _ArtistsTabState extends ConsumerState<ArtistsTab> {
  static const double _itemExtent = 72;

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sort =
        ref.watch(artistSortControllerProvider).value ?? DefaultSorts.artists;
    return AsyncValueView(
      value: ref.watch(libraryArtistsProvider),
      onRetry: () => ref.invalidate(libraryArtistsProvider),
      data: (artists) => Column(
        children: [
          LibraryListHeader(
            countLabel: l10n.artistCount(artists.length),
            sortLabel: LibraryFormat.artistSortField(sort.field, l10n),
            ascending: sort.ascending,
            onSort: () => unawaited(
              showSortSheet(
                context,
                current: sort,
                fields: ArtistSortField.values,
                label: (field) => LibraryFormat.artistSortField(field, l10n),
                onChanged: (selected) => unawaited(
                  ref
                      .read(artistSortControllerProvider.notifier)
                      .select(selected),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref
                  .read(libraryScanControllerProvider.notifier)
                  .scan(ScanMode.incremental),
              child: artists.isEmpty
                  ? const EmptyLibraryView()
                  : AlphabetIndexOverlay(
                      enabled: sort.field == ArtistSortField.name,
                      labels: [for (final artist in artists) artist.name],
                      onJumpTo: (index) => _scrollController.jumpTo(
                        math.min(
                          index * _itemExtent,
                          _scrollController.position.maxScrollExtent,
                        ),
                      ),
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemExtent: _itemExtent,
                        itemCount: artists.length,
                        itemBuilder: (context, index) => _ArtistTile(
                          key: ValueKey(artists[index].id),
                          artist: artists[index],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtistTile extends StatelessWidget {
  const _ArtistTile({required this.artist, super.key});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: ArtistAvatar(artist: artist, size: 48),
      title: Text(
        LibraryFormat.artist(artist.name, l10n),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${l10n.albumCount(artist.albumCount)} · '
        '${l10n.trackCount(artist.trackCount)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 28),
      onTap: () => unawaited(context.push(AppRoutes.artist(artist.id))),
    );
  }
}
