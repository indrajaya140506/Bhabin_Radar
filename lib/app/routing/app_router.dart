import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/services/image_picker_service.dart';
import '../../core/services/location_service.dart';
import '../../features/map/data/report_map_repository.dart';
import '../../features/map/presentation/providers/report_map_provider.dart';
import '../../features/map/presentation/screens/report_map_screen.dart';
import '../../features/reports/data/report_submission_repository.dart';
import '../../features/reports/presentation/providers/report_provider.dart';
import '../../features/reports/presentation/screens/report_form_screen.dart';
import '../navigation/role_navigation_shell.dart';
import '../screens/change_email_screen.dart';
import '../screens/change_password_screen.dart';
import '../screens/login_screen.dart';
import '../screens/navigation_placeholder_screen.dart';
import '../screens/register_screen.dart';
import 'app_routes.dart';
import 'session_provider.dart';

GoRouter createAppRouter(
  SessionProvider sessionProvider, {
  String initialLocation = AppRoutes.login,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: sessionProvider,
    redirect: (context, state) {
      if (sessionProvider.isLoading) {
        return null;
      }
      final path = state.uri.path;
      final session = sessionProvider.session;
      final isPublicRoute =
          path == AppRoutes.login || path == AppRoutes.register;

      if (session == null) {
        return isPublicRoute ? null : AppRoutes.login;
      }

      final homeRoute = _homeRouteForRole(session.role);
      if (isPublicRoute) {
        return homeRoute;
      }
      if (path.startsWith('/user/') && session.role != AppRole.user) {
        return homeRoute;
      }
      if (path.startsWith('/admin/') && session.role != AppRole.admin) {
        return homeRoute;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.changeEmail,
        builder: (context, state) => const ChangeEmailScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => RoleNavigationShell(
          role: AppRole.user,
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.userHome,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Home'),
          ),
          GoRoute(
            path: AppRoutes.userReports,
            builder: (context, state) => ChangeNotifierProvider<ReportProvider>(
              create: (_) => ReportProvider(
                repository: const BlockedReportSubmissionRepository(),
                imagePickerService: ImagePickerService(),
                locationService: LocationService(),
              ),
              child: const ReportFormScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.userHistory,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Riwayat'),
          ),
          GoRoute(
            path: AppRoutes.userNotifications,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Notifikasi'),
          ),
          GoRoute(
            path: AppRoutes.userProfile,
            builder: (context, state) => const NavigationPlaceholderScreen(
              title: 'Profil',
              showAccountActions: true,
            ),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => RoleNavigationShell(
          role: AppRole.admin,
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.adminDashboard,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Dashboard'),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Data Laporan'),
          ),
          GoRoute(
            path: AppRoutes.adminMap,
            builder: (context, state) => _ReportMapRoute(
              adminRegionId: sessionProvider.session?.regionId ?? '',
            ),
          ),
          GoRoute(
            path: AppRoutes.adminNotifications,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Notifikasi'),
          ),
          GoRoute(
            path: AppRoutes.adminProfile,
            builder: (context, state) => const NavigationPlaceholderScreen(
              title: 'Profil',
              showAccountActions: true,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Halaman tidak ditemukan'))),
  );
}

class _ReportMapRoute extends StatelessWidget {
  const _ReportMapRoute({required this.adminRegionId});

  final String adminRegionId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReportMapProvider>(
      create: (_) => ReportMapProvider(
        repository: ReportMapRepositoryImpl(
          dataSource: InMemoryReportMapDataSource(),
        ),
        adminRegionId: adminRegionId,
      ),
      child: Consumer<ReportMapProvider>(
        builder: (context, provider, _) =>
            ReportMapScreen(provider: provider, showAppBar: false),
      ),
    );
  }
}

String _homeRouteForRole(AppRole role) {
  return switch (role) {
    AppRole.user => AppRoutes.userHome,
    AppRole.admin => AppRoutes.adminDashboard,
  };
}
