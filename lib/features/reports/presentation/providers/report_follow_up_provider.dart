import 'package:flutter/foundation.dart';

import '../../data/report_follow_up_repository.dart';

const reportFollowUpStatuses = [
  'Menunggu Verifikasi',
  'Sedang Diproses',
  'Dalam Penanganan',
  'Selesai',
  'Ditolak',
];

class ReportFollowUpProvider extends ChangeNotifier {
  ReportFollowUpProvider({required ReportFollowUpRepository repository})
    : _repository = repository;

  final ReportFollowUpRepository _repository;

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<bool> submit({
    required String reportId,
    required String status,
    required String notes,
  }) async {
    if (_isSubmitting) {
      return false;
    }

    final trimmedNotes = notes.trim();
    final noteLength = trimmedNotes.runes.length;
    if (!reportFollowUpStatuses.contains(status)) {
      _errorMessage = 'Pilih status laporan yang valid.';
      notifyListeners();
      return false;
    }
    if (noteLength > 1000) {
      _errorMessage = 'Catatan tindak lanjut maksimal 1000 karakter.';
      notifyListeners();
      return false;
    }
    if (status == 'Ditolak' && (noteLength == 0 || noteLength > 500)) {
      _errorMessage = 'Alasan penolakan wajib diisi dan maksimal 500 karakter.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.saveFollowUp(
        reportId: reportId,
        status: status,
        notes: trimmedNotes.isEmpty ? null : trimmedNotes,
      );
      return true;
    } on ReportFollowUpFailure catch (failure) {
      _errorMessage = failure.message;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
