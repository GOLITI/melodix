import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/features/library/controllers/audio_permission_controller.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/ui/albums_tab.dart';
import 'package:melodix/features/library/ui/artists_tab.dart';
import 'package:melodix/features/library/ui/permission_view.dart';
import 'package:melodix/features/library/ui/scan_status_card.dart';
import 'package:melodix/features/library/ui/tracks_tab.dart';

/// Écran de la bibliothèque : écran d'autorisation tant que l'accès aux
/// fichiers audio n'est pas accordé, puis onglets Morceaux, Albums et
/// Artistes.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permission = ref.watch(audioPermissionControllerProvider);
    final granted = permission.value == AudioPermissionStatus.granted;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navLibrary),
        actions: [if (granted) const _LibraryMenu()],
      ),
      body: AsyncValueView(
        value: permission,
        onRetry: () => ref.invalidate(audioPermissionControllerProvider),
        data: (status) => status == AudioPermissionStatus.granted
            ? const _LibraryBody()
            : PermissionView(status: status),
      ),
    );
  }
}

class _LibraryMenu extends ConsumerWidget {
  const _LibraryMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isRunning = ref.watch(
      libraryScanControllerProvider.select((state) => state.isRunning),
    );
    return PopupMenuButton<ScanMode>(
      tooltip: l10n.moreActions,
      onSelected: (mode) => unawaited(
        ref.read(libraryScanControllerProvider.notifier).scan(mode),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ScanMode.full,
          enabled: !isRunning,
          child: ListTile(
            leading: const Icon(Icons.manage_search),
            title: Text(l10n.scanFull),
            subtitle: Text(l10n.scanFullHint),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _LibraryBody extends ConsumerStatefulWidget {
  const _LibraryBody();

  @override
  ConsumerState<_LibraryBody> createState() => _LibraryBodyState();
}

class _LibraryBodyState extends ConsumerState<_LibraryBody> {
  @override
  void initState() {
    super.initState();
    // Scan incrémental à la première ouverture de la session.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(libraryScanControllerProvider.notifier).scanOnStartup(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ScanStatusCard(),
          ),
          TabBar(
            tabs: [
              Tab(text: l10n.libraryTabTracks),
              Tab(text: l10n.libraryTabAlbums),
              Tab(text: l10n.libraryTabArtists),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [TracksTab(), AlbumsTab(), ArtistsTab()],
            ),
          ),
        ],
      ),
    );
  }
}
