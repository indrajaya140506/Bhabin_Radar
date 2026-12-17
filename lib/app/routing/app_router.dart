import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/image_picker_service.dart';
import '../../core/services/location_service.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/dashboards/data/dashboard_repository.dart';
import '../../features/dashboards/presentation/providers/admin_dashboard_provider.dart';
import '../../features/dashboards/presentation/providers/user_dashboard_provider.dart';
import '../../features/dashboards/presentation/screens/admin_dashboard_screen.dart';
import '../../features/dashboards/presentation/screens/user_dashboard_screen.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../../features/notifications/presentation/screens/user_notifications_screen.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/providers/user_profile_provider.dart';
import '../../features/profile/presentation/screens/user_profile_screen.dart';
import '../../features/reports/data/admin_report_repository.dart';
import '../../features/reports/data/report_submission_repository.dart';
import '../../features/reports/data/user_report_repository.dart';
import '../../features/reports/presentation/providers/admin_report_provider.dart';
import '../../features/reports/presentation/providers/report_provider.dart';
import '../../features/reports/presentation/providers/user_report_provider.dart';
import '../../features/reports/presentation/screens/admin_report_detail_screen.dart';
import '../../features/reports/presentation/screens/admin_report_list_screen.dart';
import '../../features/reports/presentation/screens/report_form_screen.dart';
import '../../features/reports/presentation/screens/report_history_screen.dart';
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
  DashboardRepository? dashboardRepository,
  UserReportRepository? userReportRepository,
  NotificationRepository? notificationRepository,
  ProfileRepository? profileRepository,
  AdminReportRepository? adminReportRepository,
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
                ChangeNotifierProvider<UserDashboardProvider>(
                  create: (_) => UserDashboardProvider(
                    repository:
                        dashboardRepository ??
                        SupabaseDashboardRepository(Supabase.instance.client),
                  ),
                  child: UserDashboardScreen(
                    onCreateReportPressed: () =>
                        context.go(AppRoutes.userReports),
                    onViewHistoryPressed: () =>
                        context.go(AppRoutes.userHistory),
                    onOpenReportPressed: (_) =>
                        context.go(AppRoutes.userHistory),
                  ),
                ),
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
                ChangeNotifierProvider<UserReportProvider>(
                  create: (_) => UserReportProvider(
                    repository:
                        userReportRepository ??
                        SupabaseUserReportRepository(Supabase.instance.client),
                  ),
                  child: const ReportHistoryScreen(),
                ),
          ),
          GoRoute(
            path: AppRoutes.userNotifications,
            builder: (context, state) =>
                ChangeNotifierProvider<NotificationProvider>(
                  create: (_) => NotificationProvider(
                    repository:
                        notificationRepository ??
                        SupabaseNotificationRepository(
                          Supabase.instance.client,
                        ),
                  ),
                  child: const UserNotificationsScreen(),
                ),
          ),
          GoRoute(
            path: AppRoutes.userProfile,
            builder: (context, state) =>
                ChangeNotifierProvider<UserProfileProvider>(
                  create: (_) => UserProfileProvider(
                    repository:
                        profileRepository ??
                        SupabaseProfileRepository(Supabase.instance.client),
                  ),
                  child: UserProfileScreen(
                    onSignOut: () async {
                      final authProvider = context.read<AuthProvider>();
                      await authProvider.signOut();
                      final errorMessage = authProvider.errorMessage;
                      if (errorMessage != null && context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(errorMessage)));
                      }
                    },
                  ),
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
                ChangeNotifierProvider<AdminDashboardProvider>(
                  create: (_) => AdminDashboardProvider(
                    repository:
                        dashboardRepository ??
                        SupabaseDashboardRepository(Supabase.instance.client),
                  ),
                  child: AdminDashboardScreen(
                    onOpenReportsPressed: () =>
                        context.go(AppRoutes.adminReports),
                    onOpenNotificationsPressed: () =>
                        context.go(AppRoutes.adminNotifications),
                    onOpenReportPressed: (_) =>
                        context.go(AppRoutes.adminReports),
                  ),
                ),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (context, state) =>
                ChangeNotifierProvider<AdminReportProvider>(
                  create: (_) => AdminReportProvider(
                    repository:
                        adminReportRepository ??
                        SupabaseAdminReportRepository(Supabase.instance.client),
                  ),
                  child: Builder(
                    builder: (reportContext) => AdminReportListScreen(
                      onOpenDetail: (reportId) {
                        final provider = reportContext
                            .read<AdminReportProvider>();
                        Navigator.of(reportContext).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ChangeNotifierProvider<
                                  AdminReportProvider
                                >.value(
                                  value: provider,
                                  child: AdminReportDetailScreen(
                                    reportId: reportId,
                                  ),
                                ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
          ),
          GoRoute(
            path: AppRoutes.adminMap,
            builder: (context, state) =>
                const NavigationPlaceholderScreen(title: 'Peta Lokasi'),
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

String _homeRouteForRole(AppRole role) {
  return switch (role) {
    AppRole.user => AppRoutes.userHome,
    AppRole.admin => AppRoutes.adminDashboard,
  };
}
