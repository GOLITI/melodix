import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/library/ui/track_actions/track_action_registry.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Ouvre la feuille d'actions de [track], composant partagé par tous les
/// écrans qui affichent des morceaux.
Future<void> showTrackActionsSheet(
  BuildContext context,
  Track track, {
  TrackActionOrigin origin = TrackActionOrigin.library,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheetContext) => TrackActionsSheet(
    track: track,
    origin: origin,
    onSelected: (action) {
      Navigator.of(sheetContext).pop();
      action.onSelected(context, track, origin);
    },
  ),
);

class TrackActionsSheet extends ConsumerWidget {
  const TrackActionsSheet({
    required this.track,
    required this.origin,
    required this.onSelected,
    super.key,
  });

  final Track track;
  final TrackActionOrigin origin;
  final ValueChanged<TrackAction> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref
        .watch(trackActionsProvider)
        .where((action) => action.isVisible(track, origin));
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Artwork(path: track.artworkPath, size: 56),
              title: Text(
                track.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${LibraryFormat.artist(track.artistName, l10n)} • '
                '${LibraryFormat.album(track.albumTitle, l10n)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Divider(),
            for (final action in actions)
              ListTile(
                leading: Icon(action.icon),
                title: Text(action.label(l10n)),
                onTap: () => onSelected(action),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
