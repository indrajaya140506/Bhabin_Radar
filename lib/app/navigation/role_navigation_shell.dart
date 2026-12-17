import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_routes.dart';
import '../routing/session_provider.dart';

class RoleNavigationShell extends StatelessWidget {
  const RoleNavigationShell({
    super.key,
    required this.role,
    required this.location,
    required this.child,
  });

  final AppRole role;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final destinations = _destinationsForRole(role);
    final selectedIndex = _selectedIndex(destinations, location);
    final selectedDestination = destinations[selectedIndex];

    return Scaffold(
      appBar: AppBar(title: Text(selectedDestination.label)),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          context.go(destinations[index].route);
        },
        destinations: [
          for (final destination in destinations)
            NavigationDestination(
              key: ValueKey('navigation-${destination.label}'),
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }

  int _selectedIndex(List<_NavigationDestination> destinations, String path) {
    final index = destinations.indexWhere((destination) {
      return destination.route == path ||
          path.startsWith('${destination.route}/');
    });
    return index < 0 ? 0 : index;
  }

  List<_NavigationDestination> _destinationsForRole(AppRole role) {
    return switch (role) {
      AppRole.user => const [
        _NavigationDestination(
          label: 'Home',
          route: AppRoutes.userHome,
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
        ),
        _NavigationDestination(
          label: 'Laporan',
          route: AppRoutes.userReports,
          icon: Icons.description_outlined,
          selectedIcon: Icons.description,
        ),
        _NavigationDestination(
          label: 'Riwayat',
          route: AppRoutes.userHistory,
          icon: Icons.history_outlined,
          selectedIcon: Icons.history,
        ),
        _NavigationDestination(
          label: 'Notifikasi',
          route: AppRoutes.userNotifications,
          icon: Icons.notifications_outlined,
          selectedIcon: Icons.notifications,
        ),
        _NavigationDestination(
          label: 'Profil',
          route: AppRoutes.userProfile,
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
      AppRole.admin => const [
        _NavigationDestination(
          label: 'Dashboard',
          route: AppRoutes.adminDashboard,
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
        ),
        _NavigationDestination(
          label: 'Data Laporan',
          route: AppRoutes.adminReports,
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
        ),
        _NavigationDestination(
          label: 'Peta Lokasi',
          route: AppRoutes.adminMap,
          icon: Icons.map_outlined,
          selectedIcon: Icons.map,
        ),
        _NavigationDestination(
          label: 'Notifikasi',
          route: AppRoutes.adminNotifications,
          icon: Icons.notifications_outlined,
          selectedIcon: Icons.notifications,
        ),
        _NavigationDestination(
          label: 'Profil',
          route: AppRoutes.adminProfile,
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
    };
  }
}

class _NavigationDestination {
  const _NavigationDestination({
    required this.label,
    required this.route,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData selectedIcon;
}
