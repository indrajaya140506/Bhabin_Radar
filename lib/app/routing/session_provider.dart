import 'package:flutter/foundation.dart';

enum AppRole { user, admin }

@immutable
class AppSession {
  const AppSession({required this.role, this.regionId});

  final AppRole role;
  final String? regionId;
}

/// Holds the server-resolved role used by routing; backend policies remain authoritative.
class SessionProvider extends ChangeNotifier {
  SessionProvider({AppSession? initialSession, bool isLoading = false})
    : _session = initialSession,
      _isLoading = isLoading;

  AppSession? _session;
  bool _isLoading;

  AppSession? get session => _session;

  bool get isLoading => _isLoading;

  bool get isAuthenticated => _session != null;

  void setSession(AppSession? session) {
    if (identical(_session, session) && !_isLoading) {
      return;
    }
    _session = session;
    _isLoading = false;
    notifyListeners();
  }

  void setLoading(bool isLoading) {
    if (_isLoading == isLoading) {
      return;
    }
    _isLoading = isLoading;
    notifyListeners();
  }
}
