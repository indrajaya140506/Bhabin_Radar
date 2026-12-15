import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'routing/app_router.dart';
import 'routing/app_routes.dart';
import 'routing/session_provider.dart';
import 'theme/app_theme.dart';

class BhabinRadarApp extends StatefulWidget {
  const BhabinRadarApp({super.key})
    : initialSession = null,
      initialLocation = AppRoutes.login;

  @visibleForTesting
  const BhabinRadarApp.forTesting({
    super.key,
    this.initialSession,
    this.initialLocation = AppRoutes.login,
  });

  final AppSession? initialSession;
  final String initialLocation;

  @override
  State<BhabinRadarApp> createState() => _BhabinRadarAppState();
}

class _BhabinRadarAppState extends State<BhabinRadarApp> {
  late final SessionProvider _sessionProvider = SessionProvider(
    initialSession: widget.initialSession,
  );
  late final _router = createAppRouter(
    _sessionProvider,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    _sessionProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SessionProvider>.value(
      value: _sessionProvider,
      child: MaterialApp.router(
        title: 'BHABIN RADAR',
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
