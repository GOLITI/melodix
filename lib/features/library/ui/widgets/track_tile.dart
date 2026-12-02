import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/playing_indicator.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/favorites/ui/favorite_button.dart';
import 'package:melodix/features/library/controllers/track_selection_controller.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Ligne de morceau de hauteur fixe ([extent]) : pochette (ou numéro de
/// piste), titre, artiste et album, durée et menu d'actions. Un appui lance
/// la lecture ([onTap]) ; le morceau en cours est mis en évidence.
///
/// Sélection multiple : un appui long sélectionne la ligne ; pendant la
/// sélection, un appui la sélectionne ou la désélectionne.
class TrackTile extends ConsumerWidget {
  const TrackTile({
    required this.track,
    required this.onShowActions,
    this.onTap,
    this.isCurrent = false,
    this.isPlaying = false,
    this.subtitle,
    this.leading,
    this.dragHandle,
    super.key,
  });

  /// Hauteur d'une ligne : les listes l'utilisent comme `itemExtent`.
  static const double extent = 72;

  final Track track;
  final VoidCallback onShowActions;

  /// Appui sur la ligne ; à défaut, ouvre la feuille d'actions.
  final VoidCallback? onTap;

  /// Morceau courant du lecteur.
  final bool isCurrent;

  /// Lecture en cours (anime l'indicateur du morceau courant).
  final bool isPlaying;

  /// Remplace le sous-titre « artiste • album ».
  final String? subtitle;

  /// Remplace la pochette (par exemple le numéro de piste d'un album).
  final Widget? leading;

  /// Poignée de réorganisation, avant la pochette (playlists).
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(isSelectingProvider);
    final selected = ref.watch(isTrackSelectedProvider(track.id));
    final selection = ref.read(trackSelectionProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondaryText =
        subtitle ??
        '${LibraryFormat.artist(track.artistName, l10n)} • '
            '${LibraryFormat.album(track.albumTitle, l10n)}';
    final artwork = selected
        ? SizedBox.square(
            dimension: 48,
            child: CircleAvatar(
              backgroundColor: colors.secondary,
              foregroundColor: colors.onSecondary,
              child: const Icon(Icons.check),
            ),
          )
        : leading ?? Artwork(path: track.artworkPath, size: 48);
    final tile = ListTile(
      selected: selected,
      selectedColor: colors.onSurface,
      selectedTileColor: colors.secondary.withValues(alpha: 0.12),
      leading: dragHandle == null
          ? artwork
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [dragHandle!, const SizedBox(width: 4), artwork],
            ),
      title: Row(
        children: [
          if (isCurrent) ...[
            PlayingIndicator(animating: isPlaying, size: 14),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: isCurrent ? TextStyle(color: colors.secondary) : null,
            ),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          if (!track.isAvailable) ...[
            Icon(
              Icons.link_off,
              size: 16,
              color: colors.error,
              semanticLabel: l10n.trackUnavailable,
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              secondaryText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            LibraryFormat.trackDuration(track.duration),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontFeatures: LibraryFormat.tabularFigures,
            ),
          ),
          FavoriteButton(trackId: track.id),
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.moreActions,
            onPressed: onShowActions,
          ),
        ],
      ),
      contentPadding: EdgeInsetsDirectional.only(
        start: dragHandle == null ? 16 : 4,
        end: 4,
      ),
      onTap: selecting ? () => selection.toggle(track) : onTap ?? onShowActions,
      onLongPress: () => selection.toggle(track),
    );
    return SizedBox(
      height: extent,
      child: track.isAvailable ? tile : Opacity(opacity: 0.6, child: tile),
    );
  }
}
