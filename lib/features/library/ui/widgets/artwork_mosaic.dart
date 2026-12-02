import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';

/// Pochette en mosaïque (maquette Stitch) : quatre pochettes en grille, ou
/// la première seule s'il y en a moins de quatre. [badge] s'affiche au
/// centre dans une pastille.
class ArtworkMosaic extends StatelessWidget {
  const ArtworkMosaic({
    required this.paths,
    required this.size,
    this.badge,
    this.placeholderIcon = Icons.queue_music,
    super.key,
  });

  /// Pochettes des premiers albums distincts de [tracks].
  static List<String?> pathsOf(List<Track> tracks) {
    final paths = <String?>[];
    final albums = <int>{};
    for (final track in tracks) {
      if (albums.add(track.albumId)) {
        paths.add(track.artworkPath);
        if (paths.length == 4) {
          break;
        }
      }
    }
    return paths;
  }

  final List<String?> paths;
  final double size;
  final IconData? badge;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tile = size / 2;
    // Avec une pastille, jamais d'icône de remplacement derrière elle : les
    // cases sans pochette restent unies, la vignette unique prend la
    // première vraie pochette.
    Widget cell(String? path, double dimension) => badge != null && path == null
        ? SizedBox.square(dimension: dimension)
        : Artwork(
            path: path,
            size: dimension,
            borderRadius: BorderRadius.zero,
            placeholderIcon: placeholderIcon,
          );
    final single = badge == null
        ? paths.firstOrNull
        : paths.nonNulls.firstOrNull;
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Stack(
            children: [
              if (paths.length >= 4)
                Wrap(
                  children: [
                    for (final path in paths.take(4)) cell(path, tile),
                  ],
                )
              else
                cell(single, size),
              if (badge case final icon?)
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(size / 16),
                      child: Icon(
                        icon,
                        size: size / 4.8,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
