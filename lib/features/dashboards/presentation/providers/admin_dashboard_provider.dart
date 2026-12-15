import 'package:flutter/foundation.dart';

import '../../../auth/models/profile.dart';
import '../../data/dashboard_repository.dart';
import '../../models/dashboard_summary.dart';

/// Coordinates loading, data, empty, and explicit error state for the Admin dashboard.
class AdminDashboardProvider extends ChangeNotifier {
  AdminDashboardProvider({required DashboardRepository repository})
    : _repository = repository;

  final DashboardRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  AdminDashboardSummary? _summary;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AdminDashboardSummary? get summary => _summary;
  bool get hasEmptyData =>
      !_isLoading && _errorMessage == null && (_summary?.isEmpty ?? false);

  Future<void> load(Profile profile) async {
    _isLoading = true;
    _errorMessage = null;
    _notifySafely();

    try {
      _summary = await _repository.fetchAdminSummary(profile: profile);
    } on DashboardFailure catch (failure) {
      _summary = null;
      _errorMessage = failure.message;
    } catch (_) {
      _summary = null;
      _errorMessage = 'Gagal memuat ringkasan dashboard Admin. Coba lagi.';
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
