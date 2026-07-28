import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/library/providers/library_provider.dart';
import '../../features/library/screens/album_detail_screen.dart';
import '../../features/library/screens/artist_detail_screen.dart';
import '../../features/library/screens/favorites_screen.dart';
import '../../features/library/screens/home_screen.dart';
import '../../features/library/screens/library_screen.dart';
import '../../features/library/screens/playlist_detail_screen.dart';
import '../../features/library/screens/search_screen.dart';
import '../../features/onboarding/screens/permission_screen.dart';
import '../../features/player/screens/equalizer_screen.dart';
import '../../features/player/screens/now_playing_screen.dart';
import '../../features/player/screens/queue_screen.dart';
import '../../features/settings/screens/about_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../shared/widgets/app_shell.dart';

/// Bridges Riverpod state changes into a [Listenable] that go_router's
/// [GoRouter.refreshListenable] can react to, so permission changes
/// re-evaluate [GoRouter.redirect] without manually calling `router.refresh()`.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(libraryProvider.select((s) => s.permission), (_, _) {
      notifyListeners();
    });
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final permission = ref.read(libraryProvider).permission;
      final onPermissionScreen = state.matchedLocation == '/permission';

      if (permission == LibraryPermission.denied && !onPermissionScreen) {
        return '/permission';
      }
      if (permission != LibraryPermission.denied && onPermissionScreen) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/permission',
        builder: (context, state) => const PermissionScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'about',
                    builder: (context, state) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/player',
        pageBuilder: (context, state) => const MaterialPage(
          fullscreenDialog: true,
          child: NowPlayingScreen(),
        ),
        routes: [
          GoRoute(
            path: 'queue',
            builder: (context, state) => const QueueScreen(),
          ),
          GoRoute(
            path: 'equalizer',
            builder: (context, state) => const EqualizerScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/album/:id',
        builder: (context, state) =>
            AlbumDetailScreen(albumId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/artist/:id',
        builder: (context, state) => ArtistDetailScreen(
          artistId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/playlist/:id',
        builder: (context, state) => PlaylistDetailScreen(
          playlistId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
});
