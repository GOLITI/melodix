import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/routing/app_shell.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/features/library/controllers/audio_permission_controller.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/ui/albums_tab.dart';
import 'package:melodix/features/library/ui/artists_tab.dart';
import 'package:melodix/features/library/ui/permission_view.dart';
import 'package:melodix/features/library/ui/scan_progress_banner.dart';
import 'package:melodix/features/library/ui/tracks_tab.dart';

/// Accueil de l'application : écran d'autorisation (sans en-tête) tant que
/// l'accès aux fichiers audio n'est pas accordé, puis en-tête (menu et
/// recherche) et onglets Morceaux, Albums et Artistes.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permission = ref.watch(audioPermissionControllerProvider);
    final granted = permission.value == AudioPermissionStatus.granted;
    return Scaffold(
      appBar: granted
          ? AppBar(
              leading: const AppMenuButton(),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: AppBarButton(
                    icon: Icons.search,
                    tooltip: l10n.searchTitle,
                    onPressed: () => unawaited(context.push(AppRoutes.search)),
                  ),
                ),
              ],
            )
          : null,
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

class _LibraryBody extends ConsumerStatefulWidget {
  const _LibraryBody();

  @override
  ConsumerState<_LibraryBody> createState() => _LibraryBodyState();
}

class _LibraryBodyState extends ConsumerState<_LibraryBody> {
  @override
  void initState() {
    super.initState();
    // Première ouverture de la session : scan incrémental, puis demande
    // d'affichage de la notification de lecture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(libraryScanControllerProvider.notifier).scanOnStartup(),
        );
        unawaited(
          ref
              .read(audioPermissionControllerProvider.notifier)
              .requestNotificationsOnce(),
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
          const ScanProgressBanner(),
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
