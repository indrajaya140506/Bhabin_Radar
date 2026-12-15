import 'package:flutter/foundation.dart';

enum AppRole { user, admin }

@immutable
class AppSession {
  const AppSession({required this.role});

  final AppRole role;
}

/// Temporary in-memory session contract; this does not authenticate users.
class SessionProvider extends ChangeNotifier {
  SessionProvider({AppSession? initialSession}) : _session = initialSession;

  AppSession? _session;

  AppSession? get session => _session;

  bool get isAuthenticated => _session != null;

  void setSession(AppSession? session) {
    if (identical(_session, session)) {
      return;
    }
    _session = session;
    notifyListeners();
  }
}
