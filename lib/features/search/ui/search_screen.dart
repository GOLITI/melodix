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
import 'package:melodix/data/repositories/search_repository_impl.dart';
import 'package:melodix/domain/entities/search.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/features/library/controllers/track_filter_controller.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/album_card.dart';
import 'package:melodix/features/library/ui/widgets/artist_avatar.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_filter_sheet.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/search/controllers/search_controllers.dart';

/// Écran de recherche (maquette Stitch) : barre de saisie, puces de
/// catégorie, résultats regroupés (artistes, albums, morceaux) et
/// recherches récentes quand la saisie est vide.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String query) {
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    ref.read(searchQueryProvider.notifier).update(query);
  }

  /// Mémorise la saisie courante (validation ou ouverture d'un résultat).
  void _record() => unawaited(
    ref
        .read(searchRepositoryProvider)
        .record(_controller.text)
        .catchError((Object _) {}),
  );

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        titleSpacing: 0,
        title: _SearchField(
          controller: _controller,
          onChanged: (value) =>
              ref.read(searchQueryProvider.notifier).update(value),
          onSubmitted: (_) => _record(),
          onClear: () => _setQuery(''),
        ),
        actions: const [TrackFilterButton(), SizedBox(width: 4)],
      ),
      body: query.trim().isEmpty
          ? _RecentSearches(onSelected: _setQuery)
          : AsyncValueView(
              value: ref.watch(searchResultsProvider),
              onRetry: () => ref.invalidate(searchResultsProvider),
              data: (results) => results.isEmpty
                  ? _NoResults(query: query.trim())
                  : _Results(results: results, onOpen: _record),
            ),
    );
  }
}

/// Barre de saisie en pilule : loupe ambre, saisie, bouton d'effacement.
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 48,
      margin: const EdgeInsetsDirectional.only(start: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 8),
            child: Icon(Icons.search, color: colors.secondary),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 100,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                border: InputBorder.none,
                counterText: '',
                isCollapsed: true,
              ),
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => controller.text.isEmpty
                ? const SizedBox(width: 12)
                : IconButton(
                    tooltip: l10n.searchClear,
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: onClear,
                  ),
          ),
        ],
      ),
    );
  }
}

class _RecentSearches extends ConsumerWidget {
  const _RecentSearches({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final history = ref.watch(searchHistoryProvider).value ?? const [];
    final repository = ref.read(searchRepositoryProvider);
    if (history.isEmpty) {
      return StateMessage(
        icon: Icons.manage_search,
        title: l10n.searchStartTitle,
        body: l10n.searchStartBody,
      );
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.searchRecent.toUpperCase(),
                  style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1),
                ),
              ),
              TextButton(
                onPressed: () => unawaited(
                  repository.clearHistory().catchError((Object _) {}),
                ),
                child: Text(l10n.searchClearHistory),
              ),
            ],
          ),
        ),
        for (final query in history)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: l10n.searchRemoveRecent,
              icon: const Icon(Icons.close),
              onPressed: () => unawaited(
                repository.deleteHistoryEntry(query).catchError((Object _) {}),
              ),
            ),
            onTap: () => onSelected(query),
          ),
      ],
    );
  }
}

class _NoResults extends ConsumerWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filtered =
        !(ref.watch(trackFilterControllerProvider).value ?? TrackFilter.none)
            .isEmpty;
    return StateMessage(
      icon: Icons.search_off,
      title: l10n.searchNoResults(query),
      body: filtered ? l10n.searchNoResultsFiltered : null,
    );
  }
}

/// Résultats : puces de catégorie puis sections.
class _Results extends ConsumerWidget {
  const _Results({required this.results, required this.onOpen});

  final SearchResults results;

  /// Appelé à l'ouverture d'un résultat (mémorise la recherche).
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final category = ref.watch(selectedSearchCategoryProvider);
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    final player = ref.read(playerControllerProvider.notifier);
    bool shows(SearchCategory section) =>
        category == SearchCategory.all || category == section;
    final tracks = results.tracks;

    void open(String location) {
      onOpen();
      unawaited(context.push(location));
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _CategoryChips(results: results)),
        if (shows(SearchCategory.artists) && results.artists.isNotEmpty) ...[
          SliverToBoxAdapter(child: _SectionHeader(l10n.libraryTabArtists)),
          SliverList.builder(
            itemCount: results.artists.length,
            itemBuilder: (context, index) {
              final artist = results.artists[index];
              return _ResultCard(
                onTap: () => open(AppRoutes.artist(artist.id)),
                child: ListTile(
                  leading: ArtistAvatar(artist: artist, size: 48),
                  title: Text(
                    LibraryFormat.artist(artist.name, l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${l10n.albumCount(artist.albumCount)} · '
                    '${l10n.trackCount(artist.trackCount)}',
                  ),
                ),
              );
            },
          ),
        ],
        if (shows(SearchCategory.albums) && results.albums.isNotEmpty) ...[
          SliverToBoxAdapter(child: _SectionHeader(l10n.libraryTabAlbums)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // Hauteur d'une carte = largeur de la pochette + texte, comme
            // l'onglet Albums (jamais de débordement).
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                const spacing = 8.0;
                final columns = (constraints.crossAxisExtent / 200)
                    .ceil()
                    .clamp(2, 6);
                final tileWidth =
                    (constraints.crossAxisExtent - spacing * (columns - 1)) /
                    columns;
                return SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    mainAxisExtent: tileWidth + AlbumCard.textHeightOf(context),
                  ),
                  itemCount: results.albums.length,
                  itemBuilder: (context, index) {
                    final album = results.albums[index];
                    return AlbumCard(
                      key: ValueKey(album.id),
                      album: album,
                      onTap: () => open(AppRoutes.album(album.id)),
                    );
                  },
                );
              },
            ),
          ),
        ],
        if (shows(SearchCategory.tracks) && tracks.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _SectionHeader(
              l10n.libraryTabTracks,
              action: TextButton.icon(
                onPressed: () {
                  onOpen();
                  unawaited(player.playTracks(tracks, 0));
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.playAll),
              ),
            ),
          ),
          SliverFixedExtentList.builder(
            itemExtent: TrackTile.extent,
            itemCount: tracks.length,
            itemBuilder: (context, index) {
              final track = tracks[index];
              return TrackTile(
                key: ValueKey(track.id),
                track: track,
                isCurrent: track.id == currentId,
                isPlaying: playing,
                onTap: () {
                  onOpen();
                  unawaited(player.playTracks(tracks, index));
                },
                onShowActions: () =>
                    unawaited(showTrackActionsSheet(context, track)),
              );
            },
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.results});

  final SearchResults results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final selected = ref.watch(selectedSearchCategoryProvider);
    final notifier = ref.read(selectedSearchCategoryProvider.notifier);
    final chips = {
      SearchCategory.all: l10n.searchCategoryAll(results.total),
      SearchCategory.tracks: l10n.searchCategoryTracks(results.tracks.length),
      SearchCategory.albums: l10n.searchCategoryAlbums(results.albums.length),
      SearchCategory.artists: l10n.searchCategoryArtists(
        results.artists.length,
      ),
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        children: [
          for (final MapEntry(key: category, value: label) in chips.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: selected == category,
                selectedColor: colors.secondary,
                labelStyle: TextStyle(
                  color: selected == category
                      ? colors.onSecondary
                      : colors.onSurfaceVariant,
                ),
                checkmarkColor: colors.onSecondary,
                onSelected: (_) => notifier.select(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        24,
        16,
        action == null ? 24 : 8,
        8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1),
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Carte arrondie d'un résultat d'artiste.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    ),
  );
}
