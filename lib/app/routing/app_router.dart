import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/image_picker_service.dart';
import '../../core/services/location_service.dart';
import '../../features/auth/models/profile.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/dashboards/data/dashboard_repository.dart';
import '../../features/dashboards/presentation/providers/admin_dashboard_provider.dart';
import '../../features/dashboards/presentation/providers/user_dashboard_provider.dart';
import '../../features/dashboards/presentation/screens/admin_dashboard_screen.dart';
import '../../features/dashboards/presentation/screens/user_dashboard_screen.dart';
import '../../features/map/data/report_map_repository.dart';
import '../../features/map/presentation/providers/report_map_provider.dart';
import '../../features/map/presentation/screens/report_map_screen.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../../features/notifications/presentation/screens/admin_notifications_screen.dart';
import '../../features/notifications/presentation/screens/user_notifications_screen.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/providers/admin_profile_provider.dart';
import '../../features/profile/presentation/screens/admin_change_password_screen.dart';
import '../../features/profile/presentation/screens/admin_profile_edit_screen.dart';
import '../../features/profile/presentation/screens/admin_profile_screen.dart';
import '../../features/profile/presentation/providers/user_profile_provider.dart';
import '../../features/profile/presentation/screens/user_profile_screen.dart';
import '../../features/reports/data/admin_report_repository.dart';
import '../../features/reports/data/report_follow_up_repository.dart';
import '../../features/reports/data/report_submission_repository.dart';
import '../../features/reports/data/user_report_repository.dart';
import '../../features/reports/presentation/providers/admin_report_provider.dart';
import '../../features/reports/presentation/providers/report_follow_up_provider.dart';
import '../../features/reports/presentation/providers/report_provider.dart';
import '../../features/reports/presentation/providers/user_report_provider.dart';
import '../../features/reports/presentation/screens/admin_report_detail_screen.dart';
import '../../features/reports/presentation/screens/admin_report_list_screen.dart';
import '../../features/reports/presentation/screens/report_follow_up_screen.dart';
import '../../features/reports/presentation/screens/report_form_screen.dart';
import '../../features/reports/presentation/screens/report_history_screen.dart';
import '../navigation/role_navigation_shell.dart';
import '../screens/change_email_screen.dart';
import '../screens/change_password_screen.dart';
import '../screens/login_screen.dart';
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
  ReportFollowUpRepository? reportFollowUpRepository,
  ReportMapRepository? reportMapRepository,
  ReportSubmissionRepository? reportSubmissionRepository,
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
        builder: (context, state, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<UserReportProvider>(
              create: (_) => UserReportProvider(
                repository:
                    userReportRepository ??
                    SupabaseUserReportRepository(Supabase.instance.client),
              ),
            ),
          ],
          child: RoleNavigationShell(
            role: AppRole.user,
            location: state.uri.path,
            child: child,
          ),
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
                repository:
                    reportSubmissionRepository ??
                    SupabaseReportSubmissionRepository(),
                imagePickerService: ImagePickerService(),
                locationService: LocationService(),
              ),
              child: const ReportFormScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.userHistory,
            builder: (context, state) => const ReportHistoryScreen(),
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
                  child: UserProfileScreen(onSignOut: () => _signOut(context)),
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
                                    onOpenFollowUp: (selectedReportId) {
                                      final report = provider.selectedReport;
                                      if (report == null) {
                                        return;
                                      }
                                      unawaited(
                                        _openReportFollowUp(
                                          context: reportContext,
                                          provider: provider,
                                          repository: reportFollowUpRepository,
                                          reportId: selectedReportId,
                                          reportNumber: report.reportNumber,
                                          currentStatus: report.status,
                                        ),
                                      );
                                    },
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
                _AdminReportMapRoute(repository: reportMapRepository),
          ),
          GoRoute(
            path: AppRoutes.adminNotifications,
            builder: (context, state) =>
                ChangeNotifierProvider<NotificationProvider>(
                  create: (_) => NotificationProvider(
                    repository:
                        notificationRepository ??
                        SupabaseNotificationRepository(
                          Supabase.instance.client,
                        ),
                  ),
                  child: const AdminNotificationsScreen(),
                ),
          ),
          GoRoute(
            path: AppRoutes.adminProfile,
            builder: (context, state) => AdminProfileScreen(
              onEditProfile: () {
                context.push(AppRoutes.adminProfileEdit);
              },
              onChangePassword: () {
                context.push(AppRoutes.adminProfilePassword);
              },
              onSignOut: () => _signOut(context),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final repository =
                      profileRepository ??
                      SupabaseProfileRepository(Supabase.instance.client);
                  final authProvider = context.read<AuthProvider>();
                  return ChangeNotifierProvider<AdminProfileProvider>(
                    create: (_) => AdminProfileProvider(
                      repository: repository,
                      onProfileUpdated: authProvider.applyProfileUpdate,
                    ),
                    child: Scaffold(
                      appBar: AppBar(title: const Text('Edit Profil Admin')),
                      body: AdminProfileEditScreen(
                        onRequestEmailChange: () {
                          context.push(AppRoutes.changeEmail);
                        },
                      ),
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'change-password',
                builder: (context, state) => const AdminChangePasswordScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Halaman tidak ditemukan'))),
  );
}

Future<void> _openReportFollowUp({
  required BuildContext context,
  required AdminReportProvider provider,
  required ReportFollowUpRepository? repository,
  required String reportId,
  required String reportNumber,
  required String currentStatus,
}) async {
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider<ReportFollowUpProvider>(
        create: (_) => ReportFollowUpProvider(
          repository:
              repository ??
              SupabaseReportFollowUpRepository(Supabase.instance.client),
        ),
        child: ReportFollowUpScreen(
          reportId: reportId,
          reportNumber: reportNumber,
          currentStatus: currentStatus,
        ),
      ),
    ),
  );
  if (saved == true) {
    await Future.wait([provider.loadReport(reportId), provider.loadReports()]);
  }
}

class _AdminReportMapRoute extends StatelessWidget {
  const _AdminReportMapRoute({required this.repository});

  final ReportMapRepository? repository;

  @override
  Widget build(BuildContext context) {
    return Consumer2<SessionProvider, AuthProvider>(
      builder: (context, sessionProvider, authProvider, _) {
        if (sessionProvider.isLoading || authProvider.isLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Peta Lokasi Laporan')),
            body: const Center(
              child: CircularProgressIndicator(
                key: Key('admin-map-profile-loading'),
              ),
            ),
          );
        }

        final profile = authProvider.profile;
        final adminRegionId = profile?.role == ProfileRole.admin
            ? profile?.regionId ?? ''
            : '';
        return ChangeNotifierProvider<ReportMapProvider>(
          key: ValueKey(adminRegionId),
          create: (_) => ReportMapProvider(
            repository:
                repository ??
                ReportMapRepositoryImpl(
                  dataSource: SupabaseReportMapDataSource(
                    Supabase.instance.client,
                  ),
                ),
            adminRegionId: adminRegionId,
          ),
          child: Builder(
            builder: (mapContext) =>
                ReportMapScreen(provider: mapContext.read<ReportMapProvider>()),
          ),
        );
      },
    );
  }
}

String _homeRouteForRole(AppRole role) {
  return switch (role) {
    AppRole.user => AppRoutes.userHome,
    AppRole.admin => AppRoutes.adminDashboard,
  };
}

Future<void> _signOut(BuildContext context) async {
  final authProvider = context.read<AuthProvider>();
  await authProvider.signOut();
  final errorMessage = authProvider.errorMessage;
  if (errorMessage != null && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorMessage)));
  }
}
