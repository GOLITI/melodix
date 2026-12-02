import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/routing/app_shell.dart';
import 'package:melodix/features/library/ui/album_detail_screen.dart';
import 'package:melodix/features/library/ui/artist_detail_screen.dart';
import 'package:melodix/features/library/ui/library_screen.dart';
import 'package:melodix/features/playback/ui/now_playing_screen.dart';
import 'package:melodix/features/settings/ui/settings_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Routeur de l'application. L'ordre des branches suit celui des
/// destinations de [AppShell].
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.library,
    routes: [
      // Hors de la coquille : plein écran, sans barre de navigation.
      GoRoute(
        path: AppRoutes.nowPlaying,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const NowPlayingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
                position: animation.drive(
                  Tween(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeOutCubic)),
                ),
                child: child,
              ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) => const LibraryScreen(),
                routes: [
                  GoRoute(
                    path: 'album/:${AppRoutes.albumParam}',
                    builder: (context, state) => AlbumDetailScreen(
                      albumId: _idParam(state, AppRoutes.albumParam),
                    ),
                  ),
                  GoRoute(
                    path: 'artist/:${AppRoutes.artistParam}',
                    builder: (context, state) => ArtistDetailScreen(
                      artistId: _idParam(state, AppRoutes.artistParam),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey();

/// Identifiant numérique d'un paramètre de route. Une valeur invalide donne
/// `-1`, qui n'existe pas en base : l'écran affiche alors son état
/// « introuvable ».
int _idParam(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '') ?? -1;
