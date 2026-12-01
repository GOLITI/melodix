import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Ligne de morceau de hauteur fixe ([extent]) : pochette (ou numéro de
/// piste), titre, artiste et album, durée et menu d'actions.
class TrackTile extends StatelessWidget {
  const TrackTile({
    required this.track,
    required this.onShowActions,
    this.subtitle,
    this.leading,
    super.key,
  });

  /// Hauteur d'une ligne : les listes l'utilisent comme `itemExtent`.
  static const double extent = 72;

  final Track track;
  final VoidCallback onShowActions;

  /// Remplace le sous-titre « artiste • album ».
  final String? subtitle;

  /// Remplace la pochette (par exemple le numéro de piste d'un album).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondaryText =
        subtitle ??
        '${LibraryFormat.artist(track.artistName, l10n)} • '
            '${LibraryFormat.album(track.albumTitle, l10n)}';
    final tile = ListTile(
      leading: leading ?? Artwork(path: track.artworkPath, size: 48),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.moreActions,
            onPressed: onShowActions,
          ),
        ],
      ),
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      onTap: onShowActions,
      onLongPress: onShowActions,
    );
    return SizedBox(
      height: extent,
      child: track.isAvailable ? tile : Opacity(opacity: 0.6, child: tile),
    );
  }
}
