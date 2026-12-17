import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/dashboards/data/dashboard_repository.dart';
import '../features/map/data/report_map_repository.dart';
import '../features/notifications/data/notification_repository.dart';
import '../features/profile/data/profile_repository.dart';
import '../features/reports/data/admin_report_repository.dart';
import '../features/reports/data/report_follow_up_repository.dart';
import '../features/reports/data/user_report_repository.dart';
import 'routing/app_router.dart';
import 'routing/app_routes.dart';
import 'routing/session_provider.dart';
import 'theme/app_theme.dart';

class BhabinRadarApp extends StatefulWidget {
  const BhabinRadarApp({super.key})
    : initialSession = null,
      initialLocation = AppRoutes.login,
      authRepository = null,
      dashboardRepository = null,
      userReportRepository = null,
      notificationRepository = null,
      profileRepository = null,
      adminReportRepository = null,
      reportFollowUpRepository = null,
      reportMapRepository = null,
      _isTesting = false;

  @visibleForTesting
  const BhabinRadarApp.forTesting({
    super.key,
    this.initialSession,
    this.initialLocation = AppRoutes.login,
    required this.authRepository,
    this.dashboardRepository,
    this.userReportRepository,
    this.notificationRepository,
    this.profileRepository,
    this.adminReportRepository,
    this.reportFollowUpRepository,
    this.reportMapRepository,
  }) : _isTesting = true;

  final AppSession? initialSession;
  final String initialLocation;
  final AuthRepository? authRepository;
  final DashboardRepository? dashboardRepository;
  final UserReportRepository? userReportRepository;
  final NotificationRepository? notificationRepository;
  final ProfileRepository? profileRepository;
  final AdminReportRepository? adminReportRepository;
  final ReportFollowUpRepository? reportFollowUpRepository;
  final ReportMapRepository? reportMapRepository;
  final bool _isTesting;

  @override
  State<BhabinRadarApp> createState() => _BhabinRadarAppState();
}

class _BhabinRadarAppState extends State<BhabinRadarApp> {
  late final SessionProvider _sessionProvider = SessionProvider(
    initialSession: widget.initialSession,
    isLoading: !widget._isTesting && widget.initialSession == null,
  );
  late final AuthProvider _authProvider = AuthProvider(
    repository:
        widget.authRepository ??
        SupabaseAuthRepository(Supabase.instance.client),
    sessionProvider: _sessionProvider,
  );
  late final _router = createAppRouter(
    _sessionProvider,
    initialLocation: widget.initialLocation,
    dashboardRepository: widget.dashboardRepository,
    userReportRepository: widget.userReportRepository,
    notificationRepository: widget.notificationRepository,
    profileRepository: widget.profileRepository,
    adminReportRepository: widget.adminReportRepository,
    reportFollowUpRepository: widget.reportFollowUpRepository,
    reportMapRepository: widget.reportMapRepository,
  );

  @override
  void initState() {
    super.initState();
    if (!widget._isTesting) {
      unawaited(_authProvider.initialize());
    }
  }

  @override
  void dispose() {
    _router.dispose();
    _authProvider.dispose();
    _sessionProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionProvider>.value(value: _sessionProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
      ],
      child: MaterialApp.router(
        title: 'BHABIN RADAR',
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
