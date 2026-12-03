import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/playing_indicator.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';
import 'package:melodix/features/favorites/ui/favorite_button.dart';
import 'package:melodix/features/library/controllers/track_selection_controller.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Ligne de morceau de hauteur fixe ([extent]) : pochette (ou numéro de
/// piste), titre, artiste et album, durée et menu d'actions. Un appui lance
/// la lecture ([onTap]) ; le morceau en cours est mis en évidence.
///
/// Sélection multiple : un appui long sélectionne la ligne ; pendant la
/// sélection, un appui la sélectionne ou la désélectionne.
///
/// Glissements ([swipeable]) : vers la fin, ajout à la file ; vers le
/// début, favori. La ligne revient ensuite à sa place.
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
    this.swipeable = true,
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

  /// Glissements file / favori (désactivés là où le glissement supprime).
  final bool swipeable;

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
    final row = SizedBox(
      height: extent,
      child: track.isAvailable ? tile : Opacity(opacity: 0.6, child: tile),
    );
    if (!swipeable || selecting) {
      return row;
    }
    final favorite = ref.watch(isFavoriteProvider(track.id));
    return Dismissible(
      key: ValueKey(('swipe', track.id)),
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.3,
      },
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _addToQueue(context, ref);
        } else {
          await _toggleFavorite(context);
        }
        return false;
      },
      background: _SwipeBackground(
        icon: Icons.queue_music,
        label: l10n.trackActionAddToQueue,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        icon: favorite ? Icons.heart_broken_outlined : Icons.favorite,
        label: favorite ? l10n.favoriteRemove : l10n.favoriteAdd,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: row,
    );
  }

  void _addToQueue(BuildContext context, WidgetRef ref) {
    unawaited(ref.read(playerControllerProvider.notifier).addToEnd(track));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).addedToQueue(track.title)),
        ),
      );
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final added = await toggleFavorite(context, track.id);
    if (added == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? l10n.favoriteAdded(track.title)
                : l10n.favoriteRemoved(track.title),
          ),
        ),
      );
  }
}

/// Fond révélé par un glissement : icône et libellé ambre.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final IconData icon;
  final String label;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final start = alignment == AlignmentDirectional.centerStart;
    return Container(
      alignment: alignment,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: start ? null : TextDirection.rtl,
        children: [
          Icon(icon, color: colors.onSecondaryContainer),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
