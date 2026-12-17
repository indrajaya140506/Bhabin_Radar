import 'package:flutter/foundation.dart';

import '../../data/admin_report_repository.dart';
import '../../models/report_update.dart';

class AdminReportProvider extends ChangeNotifier {
  AdminReportProvider({required AdminReportRepository repository})
    : _repository = repository;

  final AdminReportRepository _repository;

  List<AdminReportView> _reports = const [];
  AdminReportView? _selectedReport;
  List<AdminReportPhoto> _reportPhotos = const [];
  List<ReportUpdate> _reportUpdates = const [];
  bool _isListLoading = false;
  bool _isDetailLoading = false;
  bool _isLoadingPhotos = false;
  bool _isLoadingUpdates = false;
  String? _listErrorMessage;
  String? _detailErrorMessage;
  String? _photoErrorMessage;
  String? _updatesErrorMessage;

  List<AdminReportView> get reports => _reports;
  AdminReportView? get selectedReport => _selectedReport;
  List<AdminReportPhoto> get reportPhotos => _reportPhotos;
  List<ReportUpdate> get reportUpdates => _reportUpdates;
  bool get isListLoading => _isListLoading;
  bool get isDetailLoading => _isDetailLoading;
  bool get isLoadingPhotos => _isLoadingPhotos;
  bool get isLoadingUpdates => _isLoadingUpdates;
  String? get listErrorMessage => _listErrorMessage;
  String? get detailErrorMessage => _detailErrorMessage;
  String? get photoErrorMessage => _photoErrorMessage;
  String? get updatesErrorMessage => _updatesErrorMessage;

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
    _photoErrorMessage = null;
    _updatesErrorMessage = null;
    _selectedReport = null;
    _reportPhotos = const [];
    _reportUpdates = const [];
    notifyListeners();
    try {
      _selectedReport = await _repository.fetchReport(reportId);
      _isDetailLoading = false;
      _isLoadingPhotos = true;
      _isLoadingUpdates = true;
      notifyListeners();
      await Future.wait([
        _loadReportPhotos(reportId),
        _loadReportUpdates(reportId),
      ]);
    } on AdminReportFailure catch (failure) {
      _detailErrorMessage = failure.message;
    } finally {
      _isDetailLoading = false;
      _isLoadingPhotos = false;
      _isLoadingUpdates = false;
      notifyListeners();
    }
  }

  Future<void> _loadReportPhotos(String reportId) async {
    try {
      _reportPhotos = await _repository.fetchSignedReportPhotos(reportId);
    } on AdminReportFailure catch (failure) {
      _photoErrorMessage = failure.message;
    }
  }

  Future<void> _loadReportUpdates(String reportId) async {
    try {
      _reportUpdates = await _repository.fetchReportUpdates(reportId);
    } on AdminReportFailure catch (failure) {
      _updatesErrorMessage = failure.message;
    }
  }
}
