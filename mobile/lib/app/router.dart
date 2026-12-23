import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/app/main_shell.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/screens/login_screen.dart';
import 'package:tepilog/features/auth/presentation/screens/register_screen.dart';
import 'package:tepilog/features/auth/presentation/screens/welcome_screen.dart';
import 'package:tepilog/features/map/presentation/screens/home_screen.dart';
import 'package:tepilog/features/map/presentation/screens/location_detail_screen.dart';
import 'package:tepilog/features/post/presentation/screens/post_detail_screen.dart';
import 'package:tepilog/features/post/presentation/screens/upload_screen.dart';
import 'package:tepilog/features/trending/presentation/screens/trending_screen.dart';
import 'package:tepilog/features/profile/presentation/screens/profile_screen.dart';
import 'package:tepilog/features/profile/presentation/screens/saved_places_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

// The bottom nav has four items but the shell has three branches: upload
// (nav 2) is pushed full screen, so profile is nav 3 and branch 2.
int navIndexForBranch(int branch) => branch >= 2 ? branch + 1 : branch;
int branchForNavIndex(int nav) => nav > 2 ? nav - 1 : nav;

const _authRoutes = {'/welcome', '/login', '/register'};

/// One router for the life of the app. It looks again at where the user may be
/// whenever they sign in or out; a new router each time would empty the form
/// they are filling in.
final routerProvider = Provider<GoRouter>((ref) {
  // Counts the changes. A bool would start out equal to the first sign-out of
  // an app that was opened signed in, and so would not tell the router.
  final signedInOrOut = ValueNotifier(0);
  ref.listen(
    authProvider.select((s) => s.status == AuthStatus.authenticated),
    (_, _) => signedInOrOut.value++,
  );

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/welcome',
    refreshListenable: signedInOrOut,
    redirect: (context, state) {
      final signedIn = ref.read(authProvider).status == AuthStatus.authenticated;
      final onAuthRoute = _authRoutes.contains(state.matchedLocation);
      if (signedIn && onAuthRoute) return '/home';
      if (!signedIn && !onAuthRoute) return '/welcome';
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Shell with bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(
            currentIndex: navIndexForBranch(navigationShell.currentIndex),
            onTabChanged: (index) {
              // Index 2 = Upload, push fullscreen instead of switching tab
              if (index == 2) {
                context.pushNamed('upload');
                return;
              }
              final branch = branchForNavIndex(index);
              navigationShell.goBranch(
                branch,
                initialLocation: branch == navigationShell.currentIndex,
              );
            },
            child: navigationShell,
          );
        },
        branches: [
          // Tab 0: Map
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Tab 1: Trending
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trending',
                name: 'trending',
                builder: (context, state) => const TrendingScreen(),
              ),
            ],
          ),
          // Tab 2: Profile (index 3 in bottom nav, but branch index 2)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Fullscreen routes (no bottom nav)
      GoRoute(
        path: '/upload',
        name: 'upload',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const UploadScreen(),
      ),
      GoRoute(
        path: '/saved',
        name: 'saved',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SavedPlacesScreen(),
      ),
      GoRoute(
        path: '/location/:id',
        name: 'location-detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return LocationDetailScreen(locationId: id);
        },
      ),
      GoRoute(
        path: '/post/:id',
        name: 'post-detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PostDetailScreen(postId: id);
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);
  ref.onDispose(signedInOrOut.dispose);
  return router;
});
