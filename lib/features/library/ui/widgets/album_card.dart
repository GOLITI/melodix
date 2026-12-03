import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Carte d'album : pochette carrée, titre et artiste (ou année).
class AlbumCard extends StatelessWidget {
  const AlbumCard({
    required this.album,
    required this.onTap,
    this.showYearInsteadOfArtist = false,
    super.key,
  });

  /// Hauteur occupée sous la pochette par les deux lignes de texte :
  /// 52 points, plus la place prise par le texte agrandi.
  static double textHeightOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(44) + 8;

  final Album album;
  final VoidCallback onTap;
  final bool showYearInsteadOfArtist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondLine = showYearInsteadOfArtist
        ? (album.year?.toString() ?? l10n.trackCount(album.trackCount))
        : LibraryFormat.artist(album.artistName, l10n);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Artwork(
            path: album.artworkPath,
            borderRadius: BorderRadius.circular(AppRadius.medium),
            placeholderIcon: Icons.album,
          ),
          const SizedBox(height: 8),
          Text(
            LibraryFormat.album(album.title, l10n),
            style: theme.textTheme.titleSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            secondLine,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
