import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


import 'features/download/download_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/map/map_screen.dart';
import 'features/poi/poi_detail_screen.dart';
import 'features/settings/settings_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/explore',
    routes: [
      ShellRoute(

        builder: (context, state, child) => _ScaffoldShell(child: child),
        routes: [
          GoRoute(
            path: '/explore',
            pageBuilder: (context, state) =>
                 NoTransitionPage(child: const ExploreScreen()),
          ),
          GoRoute(
            path: '/map',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MapScreen()),
          ),
          GoRoute(
            path: '/favorites',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: FavoritesScreen()),
          ),
          GoRoute(
            path: '/downloads',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DownloadsScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                 NoTransitionPage(child: const SettingsScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/poi/:xid',
        builder: (context, state) =>
            PoiDetailScreen(xid: Uri.decodeComponent(state.pathParameters['xid']!)),
      ),
    ],
  );
});

class _ScaffoldShell extends StatelessWidget {
  const _ScaffoldShell({required this.child});
  final Widget child;

  int _indexFromLocation(String location) {
    if (location.startsWith('/map')) return 1;
    if (location.startsWith('/favorites')) return 2;
    if (location.startsWith('/downloads')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final idx = _indexFromLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/explore');
              break;
            case 1:
              context.go('/map');
              break;
            case 2:
              context.go('/favorites');
              break;
            case 3:
              context.go('/downloads');
              break;
            case 4:
              context.go('/settings');
              break;
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Favorites'),
          NavigationDestination(icon: Icon(Icons.download), label: 'Downloads'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}