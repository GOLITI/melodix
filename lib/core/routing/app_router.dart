import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/routing/app_shell.dart';
import 'package:melodix/features/audio_effects/ui/equalizer_screen.dart';
import 'package:melodix/features/favorites/ui/favorites_screen.dart';
import 'package:melodix/features/history/ui/history_screen.dart';
import 'package:melodix/features/history/ui/listening_playlists_screens.dart';
import 'package:melodix/features/library/ui/album_detail_screen.dart';
import 'package:melodix/features/library/ui/artist_detail_screen.dart';
import 'package:melodix/features/library/ui/hidden_tracks_screen.dart';
import 'package:melodix/features/library/ui/library_screen.dart';
import 'package:melodix/features/playback/ui/now_playing_screen.dart';
import 'package:melodix/features/playlists/ui/playlist_detail_screen.dart';
import 'package:melodix/features/playlists/ui/playlists_screen.dart';
import 'package:melodix/features/playlists/ui/recently_added_screen.dart';
import 'package:melodix/features/queue/ui/queue_screen.dart';
import 'package:melodix/features/search/ui/search_screen.dart';
import 'package:melodix/features/settings/ui/excluded_folders_screen.dart';
import 'package:melodix/features/settings/ui/settings_screen.dart';
import 'package:melodix/features/stats/ui/stats_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Routeur de l'application.
///
/// L'accueil (bibliothèque, favoris, playlists et détails) vit dans [AppShell] : tiroir et
/// mini lecteur. Paramètres, Now Playing et la file s'ouvrent par-dessus, en plein
/// écran, avec un bouton de retour.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.library,
    routes: [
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
      GoRoute(
        path: AppRoutes.queue,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const QueueScreen(),
      ),
      GoRoute(
        path: AppRoutes.equalizer,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EqualizerScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'hidden',
            builder: (context, state) => const HiddenTracksScreen(),
          ),
          GoRoute(
            path: 'excluded-folders',
            builder: (context, state) => const ExcludedFoldersScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(
            path: AppRoutes.library,
            builder: (context, state) => const LibraryScreen(),
            routes: [
              GoRoute(
                path: 'search',
                builder: (context, state) => const SearchScreen(),
              ),
              GoRoute(
                path: 'favorites',
                builder: (context, state) => const FavoritesScreen(),
              ),
              GoRoute(
                path: 'history',
                builder: (context, state) => const HistoryScreen(),
              ),
              GoRoute(
                path: 'stats',
                builder: (context, state) => const StatsScreen(),
              ),
              GoRoute(
                path: 'playlists',
                builder: (context, state) => const PlaylistsScreen(),
                routes: [
                  GoRoute(
                    path: 'recent',
                    builder: (context, state) => const RecentlyAddedScreen(),
                  ),
                  GoRoute(
                    path: 'recently-played',
                    builder: (context, state) => const RecentlyPlayedScreen(),
                  ),
                  GoRoute(
                    path: 'most-played',
                    builder: (context, state) => const MostPlayedScreen(),
                  ),
                  GoRoute(
                    path: ':${AppRoutes.playlistParam}',
                    builder: (context, state) => PlaylistDetailScreen(
                      playlistId: _idParam(state, AppRoutes.playlistParam),
                    ),
                  ),
                ],
              ),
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
