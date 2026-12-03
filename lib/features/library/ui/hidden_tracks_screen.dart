import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/controllers/track_commands_controller.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Morceaux masqués, réaffichables un par un (Paramètres).
class HiddenTracksScreen extends ConsumerWidget {
  const HiddenTracksScreen({super.key});

  Future<void> _unhide(BuildContext context, WidgetRef ref, Track track) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final String message;
    try {
      await ref.read(trackCommandsProvider.notifier).unhide([track]);
      message = l10n.unhiddenTrack(track.title);
    } on Failure {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.hiddenTracksTitle),
      ),
      body: AsyncValueView(
        value: ref.watch(hiddenTracksProvider),
        onRetry: () => ref.invalidate(hiddenTracksProvider),
        data: (tracks) => tracks.isEmpty
            ? StateMessage(
                icon: Icons.visibility_outlined,
                title: l10n.hiddenTracksEmpty,
                body: l10n.hiddenTracksEmptyBody,
              )
            : ListView.builder(
                itemCount: tracks.length,
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  return ListTile(
                    key: ValueKey(track.id),
                    leading: Artwork(path: track.artworkPath, size: 48),
                    title: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      LibraryFormat.artist(track.artistName, l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: TextButton(
                      onPressed: () => unawaited(_unhide(context, ref, track)),
                      child: Text(l10n.unhide),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
