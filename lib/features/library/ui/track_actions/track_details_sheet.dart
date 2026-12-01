import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:path/path.dart' as p;

/// Affiche les informations détaillées du fichier d'un morceau.
Future<void> showTrackDetailsSheet(BuildContext context, Track track) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, controller) =>
            TrackDetailsSheet(track: track, scrollController: controller),
      ),
    );

class TrackDetailsSheet extends StatelessWidget {
  const TrackDetailsSheet({
    required this.track,
    this.scrollController,
    super.key,
  });

  final Track track;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = <(String, String)>[
      (l10n.sortFieldArtist, LibraryFormat.artist(track.artistName, l10n)),
      (l10n.sortFieldAlbum, LibraryFormat.album(track.albumTitle, l10n)),
      (l10n.detailsDuration, LibraryFormat.trackDuration(track.duration)),
      if (track.trackNumber case final number?)
        (l10n.detailsTrackNumber, '$number'),
      if (track.discNumber case final number?)
        (l10n.detailsDiscNumber, '$number'),
      if (track.year case final year?) (l10n.detailsYear, '$year'),
      if (track.genre case final genre?) (l10n.detailsGenre, genre),
      (l10n.detailsFormat, track.format),
      if (track.bitrateKbps case final kbps?)
        (l10n.detailsBitrate, l10n.bitrateValue(kbps)),
      (l10n.detailsSize, LibraryFormat.fileSize(track.fileSize, l10n)),
      (l10n.detailsDateAdded, LibraryFormat.dateTime(track.dateAdded, context)),
      (
        l10n.detailsDateModified,
        LibraryFormat.dateTime(track.dateModified, context),
      ),
      (l10n.detailsLocation, p.dirname(track.filePath)),
    ];
    return SafeArea(
      child: ListView(
        controller: scrollController,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              track.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (!track.isAvailable)
            ListTile(
              leading: Icon(
                Icons.link_off,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(l10n.trackUnavailable),
            ),
          for (final (label, value) in entries)
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(label),
              subtitle: SelectableText(value),
            ),
        ],
      ),
    );
  }
}
