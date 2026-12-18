
import 'dart:ui';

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

  static const Color _background = Color(0xFFFAF8F9);

  @override
  Widget build(BuildContext context) {
    final destinations = _destinationsForRole(role);
    final selectedIndex = _selectedIndex(destinations, location);

    return Scaffold(
      backgroundColor: _background,
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: _GlassNavigationBar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              context.go(destinations[index].route);
            },
          ),
        ),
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
            label: 'Laporan',
            route: AppRoutes.adminReports,
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment,
          ),
          _NavigationDestination(
            label: 'Lokasi',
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

class _GlassNavigationBar extends StatelessWidget {
  const _GlassNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<_NavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 76,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFF858B90).withOpacity(0.30),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: Colors.white.withOpacity(0.65),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              for (int index = 0; index < destinations.length; index++)
                Expanded(
                  child: _GlassNavigationItem(
                    destination: destinations[index],
                    selected: selectedIndex == index,
                    onTap: () => onDestinationSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassNavigationItem extends StatelessWidget {
  const _GlassNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;

  static const Color _burgundy = Color(0xFF650D2D);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withOpacity(0.48)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(35),
          border: selected
              ? Border.all(
                  color: Colors.white.withOpacity(0.65),
                  width: 1,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? destination.selectedIcon : destination.icon,
              size: 23,
              color: selected
                  ? _burgundy
                  : Colors.white.withOpacity(0.95),
            ),
            const SizedBox(height: 4),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'SF Pro Display',
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? _burgundy
                    : Colors.white.withOpacity(0.95),
              ),
            ),
          ],
        ),
      ),
    );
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
