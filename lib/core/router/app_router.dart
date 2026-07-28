import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_emergency_giver/core/widgets/app_shell.dart';
import 'package:health_emergency_giver/features/auth/application/auth_providers.dart';
import 'package:health_emergency_giver/features/auth/presentation/login_screen.dart';
import 'package:health_emergency_giver/features/history/presentation/history_screen.dart';
import 'package:health_emergency_giver/features/home/presentation/home_screen.dart';
import 'package:health_emergency_giver/features/notifications/presentation/notification_detail_screen.dart';
import 'package:health_emergency_giver/features/notifications/presentation/notifications_list_screen.dart';
import 'package:health_emergency_giver/features/profile/presentation/profile_screen.dart';
import 'package:health_emergency_giver/features/settings/presentation/settings_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/notifications/:id',
        builder: (context, state) => NotificationDetailScreen(
          reponseId: state.pathParameters['id']!,
        ),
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
                path: '/notifications',
                builder: (context, state) => const NotificationsListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final onLogin = state.matchedLocation == '/login';

      // Tant que l'état d'authentification n'est pas encore connu, on ne
      // redirige pas pour éviter un flash vers /login.
      if (authState.isLoading && !authState.hasValue) return null;

      final user = authState.value;
      if (user == null) {
        return onLogin ? null : '/login';
      }

      // Pas d'étape d'onboarding côté app Donneur : le compte est déjà
      // créé par l'admin avant la première connexion.
      if (onLogin) return '/home';
      return null;
    },
  );

  ref.onDispose(router.dispose);
  return router;
});
