import 'package:flutter/foundation.dart';

import '../../data/admin_report_repository.dart';

class AdminReportProvider extends ChangeNotifier {
  AdminReportProvider({required AdminReportRepository repository})
    : _repository = repository;

  final AdminReportRepository _repository;

  List<AdminReportView> _reports = const [];
  AdminReportView? _selectedReport;
  bool _isListLoading = false;
  bool _isDetailLoading = false;
  String? _listErrorMessage;
  String? _detailErrorMessage;

  List<AdminReportView> get reports => _reports;
  AdminReportView? get selectedReport => _selectedReport;
  bool get isListLoading => _isListLoading;
  bool get isDetailLoading => _isDetailLoading;
  String? get listErrorMessage => _listErrorMessage;
  String? get detailErrorMessage => _detailErrorMessage;

  Future<void> loadReports() async {
    _isListLoading = true;
    _listErrorMessage = null;
    notifyListeners();
    try {
      _reports = await _repository.fetchReports();
    } on AdminReportFailure catch (failure) {
      _listErrorMessage = failure.message;
    } finally {
      _isListLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReport(String reportId) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedReport = null;
    notifyListeners();
    try {
      _selectedReport = await _repository.fetchReport(reportId);
    } on AdminReportFailure catch (failure) {
      _detailErrorMessage = failure.message;
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }
}
