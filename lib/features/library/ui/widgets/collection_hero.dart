import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';

/// Carte d'en-tête d'une collection de morceaux (maquette Stitch) :
/// mosaïque, surtitre ambre, titre, détails, puis « Tout lire » et
/// « Aléatoire ». Partagée par les favoris et les playlists.
class CollectionHero extends StatelessWidget {
  const CollectionHero({
    required this.artwork,
    required this.label,
    required this.title,
    required this.details,
    required this.onPlayAll,
    required this.onShuffle,
    this.trailing,
    super.key,
  });

  final Widget artwork;

  /// Surtitre, affiché en majuscules.
  final String label;
  final String title;
  final String details;
  final VoidCallback? onPlayAll;
  final VoidCallback? onShuffle;

  /// Action en haut à droite (menu de la playlist).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.small),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  artwork,
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          details,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.secondary,
                        foregroundColor: colors.onSecondary,
                        minimumSize: const Size.fromHeight(48),
                        shape: buttonShape,
                      ),
                      onPressed: onPlayAll,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.playAll),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.surfaceContainerHighest,
                        foregroundColor: colors.onSurface,
                        minimumSize: const Size.fromHeight(48),
                        shape: buttonShape,
                      ),
                      onPressed: onShuffle,
                      icon: const Icon(Icons.shuffle),
                      label: Text(l10n.playerShuffle),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
