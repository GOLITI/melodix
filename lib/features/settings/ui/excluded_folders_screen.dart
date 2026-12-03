import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/excluded_folders.dart';
import 'package:melodix/features/library/controllers/track_filter_controller.dart';
import 'package:melodix/features/settings/controllers/library_settings_controller.dart';
import 'package:path/path.dart' as p;

/// Dossiers exclus de la bibliothèque : liste, retrait, ajout parmi les
/// dossiers qui contiennent de la musique.
class ExcludedFoldersScreen extends ConsumerWidget {
  const ExcludedFoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final libraryFolders =
        ref.watch(filterOptionsProvider).value?.folders ?? const [];
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.excludedFoldersTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_pickFolder(context, ref, libraryFolders)),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: Text(l10n.excludedFoldersAdd),
      ),
      body: AsyncValueView(
        value: ref.watch(excludedFoldersProvider),
        onRetry: () => ref.invalidate(excludedFoldersProvider),
        data: (folders) => folders.isEmpty
            ? StateMessage(
                icon: Icons.folder_off_outlined,
                title: l10n.excludedFoldersEmpty,
                body: l10n.excludedFoldersEmptyBody,
              )
            : _FolderList(folders: folders),
      ),
    );
  }
}

class _FolderList extends ConsumerWidget {
  const _FolderList({required this.folders});

  final ExcludedFolders folders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final paths = folders.paths.toList()..sort();
    return ListView(
      // Marge basse : le dernier dossier reste visible sous le bouton.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Text(
          l10n.excludedFoldersBody,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        for (final path in paths)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.folder_off_outlined),
            title: Text(p.posix.basename(path)),
            subtitle: Text(path, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: l10n.excludedFoldersRemove,
              icon: const Icon(Icons.close),
              onPressed: () => unawaited(
                _run(
                  context,
                  () =>
                      ref.read(librarySettingsProvider.notifier).include(path),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Choix d'un dossier à exclure parmi [libraryFolders] (ceux qui
/// contiennent de la musique), hors dossiers déjà exclus.
Future<void> _pickFolder(
  BuildContext context,
  WidgetRef ref,
  List<String> libraryFolders,
) async {
  final l10n = AppLocalizations.of(context);
  final excluded =
      ref.read(excludedFoldersProvider).value ?? ExcludedFolders.none;
  final folders = [
    for (final folder in libraryFolders)
      if (!excluded.paths.contains(folder)) folder,
  ];
  final chosen = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: folders.isEmpty
            ? Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Text(l10n.excludedFoldersPickerEmpty),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text(
                      l10n.excludedFoldersAdd,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final folder in folders)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: const Icon(Icons.folder_outlined),
                      title: Text(p.posix.basename(folder)),
                      subtitle: Text(
                        folder,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => Navigator.pop(context, folder),
                    ),
                ],
              ),
      ),
    ),
  );
  if (chosen != null && context.mounted) {
    await _run(
      context,
      () => ref.read(librarySettingsProvider.notifier).exclude(chosen),
    );
  }
}

/// Exécute [command] ; un échec d'enregistrement est signalé.
Future<void> _run(BuildContext context, Future<void> Function() command) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).settingsError;
  try {
    await command();
  } on Failure {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
