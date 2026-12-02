import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';

/// Écran depuis lequel la feuille d'actions est ouverte : permet de masquer
/// une action sans objet (« Aller à l'album » depuis cet album).
final class TrackActionOrigin {
  const TrackActionOrigin({
    this.albumId,
    this.artistId,
    this.playlistId,
    this.playlistPosition,
  });

  static const TrackActionOrigin library = TrackActionOrigin();

  final int? albumId;
  final int? artistId;

  /// Playlist affichée et position de l'entrée (retrait de la playlist).
  final int? playlistId;
  final int? playlistPosition;
}

/// Action proposée dans la feuille d'actions d'un morceau.
///
/// Chaque fonctionnalité déclare ses actions dans un provider ajouté au
/// registre `trackActionsProvider`. [order] fixe la position : plages
/// réservées par fonctionnalité (F1 : 900 à 999, en bas de feuille ; les
/// actions de lecture de F2 viendront en tête).
@immutable
final class TrackAction {
  const TrackAction({
    required this.id,
    required this.order,
    required this.icon,
    required this.label,
    required this.onSelected,
    this.isVisible = _alwaysVisible,
  });

  final String id;
  final int order;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;

  /// Indique si l'action s'applique à [track] depuis [origin].
  final bool Function(Track track, TrackActionOrigin origin) isVisible;

  /// Exécutée après la fermeture de la feuille, avec le contexte de l'écran
  /// qui l'a ouverte.
  final void Function(
    BuildContext context,
    Track track,
    TrackActionOrigin origin,
  )
  onSelected;

  static bool _alwaysVisible(Track track, TrackActionOrigin origin) => true;
}
