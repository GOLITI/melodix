import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/features/library/controllers/track_filter_controller.dart';
import 'package:path/path.dart' as p;

/// Bouton « Filtres » avec le nombre de filtres actifs en pastille.
class TrackFilterButton extends ConsumerWidget {
  const TrackFilterButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final count =
        ref.watch(trackFilterControllerProvider).value?.activeCount ?? 0;
    return IconButton(
      tooltip: l10n.filtersTitle,
      isSelected: count > 0,
      selectedIcon: Badge.count(
        count: count,
        backgroundColor: colors.secondary,
        textColor: colors.onSecondary,
        child: Icon(Icons.tune, color: colors.secondary),
      ),
      icon: const Icon(Icons.tune),
      onPressed: () => unawaited(showTrackFilterSheet(context)),
    );
  }
}

/// Ouvre la feuille de filtres ; les filtres sont enregistrés à
/// l'application.
Future<void> showTrackFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const _TrackFilterSheet(),
    );

class _TrackFilterSheet extends ConsumerStatefulWidget {
  const _TrackFilterSheet();

  @override
  ConsumerState<_TrackFilterSheet> createState() => _TrackFilterSheetState();
}

class _TrackFilterSheetState extends ConsumerState<_TrackFilterSheet> {
  late TrackFilter _draft =
      ref.read(trackFilterControllerProvider).value ?? TrackFilter.none;

  void _update(TrackFilter filter) => setState(() => _draft = filter);

  Set<T> _toggled<T>(Set<T> values, T value) => values.contains(value)
      ? ({...values}..remove(value))
      : {...values, value};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final options =
        ref.watch(filterOptionsProvider).value ?? FilterOptions.empty;

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(l10n.filtersTitle, style: theme.textTheme.titleLarge),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    title: Text(l10n.filterFavoritesOnly),
                    value: _draft.favoritesOnly,
                    onChanged: (value) =>
                        _update(_draft.copyWith(favoritesOnly: value)),
                  ),
                  section(
                    l10n.filterDuration,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final range in DurationRange.values)
                          ChoiceChip(
                            label: Text(switch (range) {
                              DurationRange.any => l10n.durationAny,
                              DurationRange.short => l10n.durationShort,
                              DurationRange.medium => l10n.durationMedium,
                              DurationRange.long => l10n.durationLong,
                            }),
                            selected: _draft.duration == range,
                            onSelected: (_) =>
                                _update(_draft.copyWith(duration: range)),
                          ),
                      ],
                    ),
                  ),
                  if (options.genres.isNotEmpty)
                    section(
                      l10n.filterGenre,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final genre in options.genres)
                            FilterChip(
                              label: Text(genre),
                              selected: _draft.genres.contains(genre),
                              onSelected: (_) => _update(
                                _draft.copyWith(
                                  genres: _toggled(_draft.genres, genre),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (options.folders.length > 1)
                    section(
                      l10n.filterFolder,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final folder in options.folders)
                            FilterChip(
                              tooltip: folder,
                              label: Text(p.posix.basename(folder)),
                              selected: _draft.folders.contains(folder),
                              onSelected: (_) => _update(
                                _draft.copyWith(
                                  folders: _toggled(_draft.folders, folder),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              // Les boutons passent l'un sous l'autre si le texte est grand.
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                overflowSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _draft.isEmpty
                        ? null
                        : () => _update(TrackFilter.none),
                    child: Text(l10n.filtersReset),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.secondary,
                      foregroundColor: theme.colorScheme.onSecondary,
                    ),
                    onPressed: () {
                      unawaited(
                        ref
                            .read(trackFilterControllerProvider.notifier)
                            .apply(_draft),
                      );
                      Navigator.of(context).pop();
                    },
                    child: Text(l10n.filtersApply),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
