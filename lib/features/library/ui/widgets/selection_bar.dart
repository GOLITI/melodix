import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/controllers/track_selection_controller.dart';

/// Barre de la sélection multiple, à la place du mini lecteur : nombre de
/// morceaux sélectionnés, ajout à une playlist et annulation.
class SelectionBar extends ConsumerWidget {
  const SelectionBar({required this.onAddToPlaylist, super.key});

  /// Ajoute la sélection à une playlist ; retourne vrai si c'est fait (la
  /// sélection est alors vidée).
  final Future<bool> Function(List<Track> tracks) onAddToPlaylist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selection = ref.watch(trackSelectionProvider);
    final controller = ref.read(trackSelectionProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.selectionClear,
                icon: const Icon(Icons.close),
                onPressed: controller.clear,
              ),
              Expanded(
                child: Text(
                  l10n.selectionCount(selection.length),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.secondary,
                  foregroundColor: colors.onSecondary,
                ),
                onPressed: () async {
                  if (await onAddToPlaylist(selection)) {
                    controller.clear();
                  }
                },
                icon: const Icon(Icons.playlist_add),
                label: Text(l10n.navPlaylists),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
