import 'package:flutter/foundation.dart';

import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/location_service.dart';
import '../../data/report_submission_repository.dart';
import '../../models/report.dart';
import '../validators/report_form_validator.dart';

enum ReportProviderStatus { initial, loading, success, error }

class ReportProvider extends ChangeNotifier {
  ReportProvider({
    required ReportSubmissionRepository repository,
    ImagePickerService? imagePickerService,
    LocationService? locationService,
    ReportFormValidator? validator,
  }) : _repository = repository,
       _imagePickerService = imagePickerService ?? ImagePickerService(),
       _locationService = locationService ?? LocationService(),
       _validator = validator ?? ReportFormValidator();

  final ReportSubmissionRepository _repository;
  final ImagePickerService _imagePickerService;
  final LocationService _locationService;
  final ReportFormValidator _validator;

  ReportProviderStatus _status = ReportProviderStatus.initial;
  String _title = '';
  String? _category;
  String _description = '';
  final List<PickedPhoto> _photos = [];
  Coordinates? _coordinates;
  Map<String, String> _validationErrors = const {};
  String? _errorMessage;
  Report? _submittedReport;
  int _draftRevision = 0;

  ReportProviderStatus get status => _status;
  String get title => _title;
  String? get category => _category;
  String get description => _description;
  List<PickedPhoto> get photos => List.unmodifiable(_photos);
  Coordinates? get coordinates => _coordinates;
  Map<String, String> get validationErrors => _validationErrors;
  String? get errorMessage => _errorMessage;
  Report? get submittedReport => _submittedReport;
  int get draftRevision => _draftRevision;
  bool get isLoading => _status == ReportProviderStatus.loading;

  void resetDraft({bool clearSubmittedReport = false}) {
    _title = '';
    _category = null;
    _description = '';
    _photos.clear();
    _coordinates = null;
    _validationErrors = const {};
    _errorMessage = null;
    if (clearSubmittedReport) {
      _submittedReport = null;
      _status = ReportProviderStatus.initial;
    }
    _draftRevision++;
    notifyListeners();
  }

  void clearSubmittedReport() {
    if (_submittedReport != null || _status == ReportProviderStatus.success) {
      _submittedReport = null;
      _status = ReportProviderStatus.initial;
      notifyListeners();
    }
  }

  void updateTitle(String value) {
    _title = value;
    _clearValidationAndOperationError();
  }

  void updateCategory(String? value) {
    _category = value;
    _clearValidationAndOperationError();
  }

  void updateDescription(String value) {
    _description = value;
    _clearValidationAndOperationError();
  }

  void removePhoto(PickedPhoto photo) {
    _photos.remove(photo);
    _clearValidationAndOperationError();
  }

  Map<String, String> validateDraft() {
    _validationErrors = _validator.validate(
      title: _title,
      category: _category,
      description: _description,
      photos: _photos,
      coordinates: _coordinates,
    );
    if (_validationErrors.isNotEmpty) {
      _status = ReportProviderStatus.error;
      _errorMessage = 'Periksa kembali data laporan Anda.';
    } else {
      _status = ReportProviderStatus.initial;
      _errorMessage = null;
    }
    notifyListeners();
    return _validationErrors;
  }

  Future<void> pickPhoto(PhotoSource source) async {
    if (isLoading) {
      return;
    }
    if (_photos.length >= ImagePickerService.maxPhotoCount) {
      _setError('Maksimal lima foto laporan.');
      return;
    }

    _startLoading();
    final result = await _imagePickerService.pick(source);
    switch (result.status) {
      case PhotoSelectionStatus.cancelled:
        _status = ReportProviderStatus.initial;
        break;
      case PhotoSelectionStatus.error:
        _setError(_localizePhotoError(result.message));
        break;
      case PhotoSelectionStatus.selected:
        final photo = result.photo;
        if (photo == null) {
          _setError('Data foto yang dipilih tidak valid.');
        } else if (_photos.any((existing) => existing.path == photo.path)) {
          _setError('Foto tersebut sudah dipilih.');
        } else {
          _photos.add(photo);
          _clearValidationAndOperationError();
        }
        break;
    }
    notifyListeners();
  }

  Future<void> acquireLocation() async {
    if (isLoading) {
      return;
    }
    _startLoading();
    final result = await _locationService.getCurrentLocation();
    if (result.status == LocationReadStatus.success &&
        result.coordinates != null) {
      _coordinates = result.coordinates;
      _clearValidationAndOperationError();
    } else {
      _setError(_locationErrorMessage(result.status));
    }
    notifyListeners();
  }

  Future<void> submit() async {
    if (isLoading) {
      return;
    }
    if (validateDraft().isNotEmpty) {
      return;
    }

    _startLoading();
    try {
      _submittedReport = await _repository.submit(
        ReportSubmission(
          title: _title.trim(),
          category: _category!,
          description: _description.trim(),
          photos: List.unmodifiable(_photos),
          coordinates: _coordinates!,
        ),
      );
      _status = ReportProviderStatus.success;
      _errorMessage = null;
    } on ReportSubmissionFailure catch (failure) {
      _setError(failure.message);
    }
    notifyListeners();
  }

  void _startLoading() {
    _status = ReportProviderStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = ReportProviderStatus.error;
    _errorMessage = message;
  }

  void _clearValidationAndOperationError() {
    _validationErrors = const {};
    _errorMessage = null;
    _status = ReportProviderStatus.initial;
    notifyListeners();
  }

  String _localizePhotoError(String? message) {
    if (message == null || message.contains('not available')) {
      return 'Kamera atau galeri tidak tersedia di perangkat ini.';
    }
    if (message.contains('5 MB')) {
      return 'Ukuran setiap foto maksimal 5 MB.';
    }
    if (message.contains('JPG')) {
      return 'Foto harus berformat JPG, JPEG, atau PNG.';
    }
    return 'Foto tidak dapat dipilih. Coba kembali.';
  }

  String _locationErrorMessage(LocationReadStatus status) {
    return switch (status) {
      LocationReadStatus.permissionDenied =>
        'Izin lokasi diperlukan untuk mengambil koordinat GPS.',
      LocationReadStatus.permissionPermanentlyDenied =>
        'Izin lokasi ditolak permanen. Aktifkan izin di pengaturan perangkat.',
      LocationReadStatus.locationServicesDisabled =>
        'Layanan lokasi tidak aktif. Aktifkan GPS untuk melanjutkan.',
      LocationReadStatus.gpsUnavailable =>
        'GPS tidak tersedia. Coba kembali saat lokasi dapat diperoleh.',
      LocationReadStatus.invalidCoordinates =>
        'Koordinat GPS tidak valid. Ambil lokasi kembali.',
      LocationReadStatus.deviceError =>
        'Lokasi GPS tidak dapat dibaca. Periksa izin dan GPS, lalu coba lagi.',
      LocationReadStatus.success => 'Lokasi GPS berhasil diperoleh.',
    };
  }
}
