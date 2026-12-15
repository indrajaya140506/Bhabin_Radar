import 'package:flutter/foundation.dart';

import '../../data/user_report_repository.dart';

class UserReportProvider extends ChangeNotifier {
  UserReportProvider({required UserReportRepository repository})
    : _repository = repository;

  final UserReportRepository _repository;

  bool _isLoadingHistory = false;
  List<UserReportSummary> _reports = const [];
  String? _historyErrorMessage;

  bool _isLoadingDetail = false;
  UserReportDetail? _selectedReport;
  String? _detailErrorMessage;
  String? _signedReportPhotoUrl;
  String? _reportPhotoErrorMessage;
  Map<String, String> _signedEvidenceUrls = const {};
  Map<String, String> _evidenceErrorMessages = const {};

  bool get isLoadingHistory => _isLoadingHistory;
  List<UserReportSummary> get reports => _reports;
  String? get historyErrorMessage => _historyErrorMessage;

  bool get isLoadingDetail => _isLoadingDetail;
  UserReportDetail? get selectedReport => _selectedReport;
  String? get detailErrorMessage => _detailErrorMessage;
  String? get signedReportPhotoUrl => _signedReportPhotoUrl;
  String? get reportPhotoErrorMessage => _reportPhotoErrorMessage;
  Map<String, String> get signedEvidenceUrls => _signedEvidenceUrls;
  Map<String, String> get evidenceErrorMessages => _evidenceErrorMessages;

  Future<void> loadHistory() async {
    _isLoadingHistory = true;
    _historyErrorMessage = null;
    notifyListeners();

    try {
      _reports = await _repository.fetchUserReports();
    } on UserReportFailure catch (failure) {
      _historyErrorMessage = failure.message;
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  Future<void> loadReportDetail(String reportId) async {
    _isLoadingDetail = true;
    _detailErrorMessage = null;
    _selectedReport = null;
    _signedReportPhotoUrl = null;
    _reportPhotoErrorMessage = null;
    _signedEvidenceUrls = const {};
    _evidenceErrorMessages = const {};
    notifyListeners();

    try {
      final detail = await _repository.fetchUserReportDetail(reportId);
      _selectedReport = detail;
      await _resolveReportMedia(detail);
    } on UserReportFailure catch (failure) {
      _detailErrorMessage = failure.message;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> _resolveReportMedia(UserReportDetail detail) async {
    try {
      _signedReportPhotoUrl = await _repository.createSignedMediaUrl(
        detail.imageUrl,
      );
    } on UserReportFailure catch (failure) {
      _reportPhotoErrorMessage = failure.message;
    }

    final resolvedEvidence = <String, String>{};
    final evidenceErrors = <String, String>{};

    for (final followUp in detail.followUps) {
      final evidencePath = followUp.evidenceUrl;
      if (evidencePath == null || evidencePath.trim().isEmpty) {
        continue;
      }
      try {
        final signedUrl = await _repository.createSignedMediaUrl(evidencePath);
        if (signedUrl != null) {
          resolvedEvidence[followUp.id] = signedUrl;
        }
      } on UserReportFailure catch (failure) {
        evidenceErrors[followUp.id] = failure.message;
      }
    }

    _signedEvidenceUrls = Map.unmodifiable(resolvedEvidence);
    _evidenceErrorMessages = Map.unmodifiable(evidenceErrors);
  }
}
