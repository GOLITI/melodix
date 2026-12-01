import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:path/path.dart' as p;

/// Liste des doublons logiques. Informative : rien n'est supprimé.
Future<void> showDuplicatesSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, controller) =>
            DuplicatesSheet(scrollController: controller),
      ),
    );

class DuplicatesSheet extends ConsumerWidget {
  const DuplicatesSheet({this.scrollController, super.key});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AsyncValueView(
      value: ref.watch(libraryDuplicatesProvider),
      onRetry: () => ref.invalidate(libraryDuplicatesProvider),
      data: (groups) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              l10n.duplicatesTitle,
              style: theme.textTheme.titleLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Text(
              l10n.duplicatesBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final group in groups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Text(
                '${group.first.title} — '
                '${LibraryFormat.artist(group.first.artistName, l10n)} · '
                '${LibraryFormat.trackDuration(group.first.duration)}',
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (final track in group.tracks)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(Icons.audio_file_outlined),
                title: Text(p.basename(track.filePath)),
                subtitle: Text(
                  p.dirname(track.filePath),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => unawaited(showTrackActionsSheet(context, track)),
              ),
          ],
        ],
      ),
    );
  }
}
