import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/controllers/library_sort_controllers.dart';
import 'package:melodix/features/library/ui/widgets/album_card.dart';
import 'package:melodix/features/library/ui/widgets/alphabet_index.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/library_state_views.dart';
import 'package:melodix/features/library/ui/widgets/list_header.dart';
import 'package:melodix/features/library/ui/widgets/sort_sheet.dart';

/// Onglet des albums : grille adaptative à la largeur de l'écran.
class AlbumsTab extends ConsumerStatefulWidget {
  const AlbumsTab({super.key});

  @override
  ConsumerState<AlbumsTab> createState() => _AlbumsTabState();
}

class _AlbumsTabState extends ConsumerState<AlbumsTab> {
  static const double _padding = 16;
  static const double _endPadding = 28;
  static const double _spacing = 16;
  static const double _maxTileWidth = 200;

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
        ref.watch(albumSortControllerProvider).value ?? DefaultSorts.albums;
    return AsyncValueView(
      value: ref.watch(libraryAlbumsProvider),
      onRetry: () => ref.invalidate(libraryAlbumsProvider),
      data: (albums) => Column(
        children: [
          LibraryListHeader(
            countLabel: l10n.albumCount(albums.length),
            sortLabel: LibraryFormat.albumSortField(sort.field, l10n),
            ascending: sort.ascending,
            onSort: () => unawaited(
              showSortSheet(
                context,
                current: sort,
                fields: AlbumSortField.values,
                label: (field) => LibraryFormat.albumSortField(field, l10n),
                onChanged: (selected) => unawaited(
                  ref
                      .read(albumSortControllerProvider.notifier)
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
              child: albums.isEmpty
                  ? const EmptyLibraryView()
                  : LayoutBuilder(
                      builder: (context, constraints) =>
                          _grid(context, albums, sort, constraints.maxWidth),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(
    BuildContext context,
    List<Album> albums,
    LibrarySort<AlbumSortField> sort,
    double width,
  ) {
    // Marge droite élargie : place réservée à l'index alphabétique.
    final available = width - _padding - _endPadding;
    final columns = math.max(
      2,
      (available / (_maxTileWidth + _spacing)).ceil(),
    );
    final tileWidth = (available - _spacing * (columns - 1)) / columns;
    final rowExtent = tileWidth + AlbumCard.textHeight;
    return AlphabetIndexOverlay(
      enabled: sort.field != AlbumSortField.year,
      labels: [
        for (final album in albums)
          sort.field == AlbumSortField.artist ? album.artistName : album.title,
      ],
      onJumpTo: (index) => _scrollController.jumpTo(
        math.min(
          (index ~/ columns) * (rowExtent + _spacing),
          _scrollController.position.maxScrollExtent,
        ),
      ),
      child: GridView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(_padding, 8, _endPadding, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: _spacing,
          crossAxisSpacing: _spacing,
          mainAxisExtent: rowExtent,
        ),
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];
          return AlbumCard(
            key: ValueKey(album.id),
            album: album,
            onTap: () => unawaited(context.push(AppRoutes.album(album.id))),
          );
        },
      ),
    );
  }
}
