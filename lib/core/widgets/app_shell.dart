import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_emergency_giver/core/theme/app_theme.dart';
import 'package:health_emergency_giver/features/notifications/application/notifications_providers.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.iconFilled);

  final String label;
  final IconData icon;
  final IconData iconFilled;
}

const _kNavItems = [
  _NavItem('Accueil', Icons.home_outlined, Icons.home_rounded),
  _NavItem(
    'Notifications',
    Icons.notifications_none_rounded,
    Icons.notifications_rounded,
  ),
  _NavItem('Historique', Icons.timeline_outlined, Icons.timeline_rounded),
  _NavItem('Profil', Icons.person_outline, Icons.person_rounded),
];

/// Coquille de navigation globale — §3.4 : toujours une barre de
/// navigation en bas, y compris sur Web/desktop (pas de rail latéral,
/// volontairement, pour rester cohérent avec l'usage mobile pour un
/// public non technophile).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingCount = ref.watch(pendingNotificationsCountProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        height: 68,
        destinations: [
          for (final (index, item) in _kNavItems.indexed)
            NavigationDestination(
              icon: _NavIcon(
                icon: item.icon,
                badgeCount: index == 1 ? pendingCount : 0,
              ),
              selectedIcon: _NavIcon(
                icon: item.iconFilled,
                color: AppColors.primary,
                badgeCount: index == 1 ? pendingCount : 0,
              ),
              label: item.label,
            ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    this.color = AppColors.textSecondary,
    this.badgeCount = 0,
  });

  final IconData icon;
  final Color color;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color);
    if (badgeCount <= 0) return iconWidget;
    return Badge(
      label: Text('$badgeCount'),
      backgroundColor: AppColors.danger,
      child: iconWidget,
    );
  }
}
