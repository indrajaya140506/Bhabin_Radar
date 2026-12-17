import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/location_service.dart';

class ReportFormValidator {
  static const List<String> categories = [
    'Pencurian',
    'Kecelakaan',
    'Keributan',
    'Gangguan ketertiban',
    'Bencana',
    'Lainnya',
  ];

  static const String titleField = 'title';
  static const String categoryField = 'category';
  static const String descriptionField = 'description';
  static const String photosField = 'photos';
  static const String coordinatesField = 'coordinates';

  ReportFormValidator({ImagePickerService? imagePickerService})
    : _imagePickerService = imagePickerService ?? ImagePickerService();

  final ImagePickerService _imagePickerService;

  Map<String, String> validate({
    required String title,
    required String? category,
    required String description,
    required List<PickedPhoto> photos,
    required Coordinates? coordinates,
  }) {
    final errors = <String, String>{};
    final trimmedTitle = title.trim();
    final trimmedDescription = description.trim();

    if (trimmedTitle.isEmpty) {
      errors[titleField] = 'Judul laporan wajib diisi.';
    } else if (trimmedTitle.length < 5 || trimmedTitle.length > 100) {
      errors[titleField] = 'Judul laporan harus 5–100 karakter.';
    }

    if (category == null || !categories.contains(category)) {
      errors[categoryField] = 'Pilih kategori laporan.';
    }

    if (trimmedDescription.isEmpty) {
      errors[descriptionField] = 'Kronologi wajib diisi.';
    } else if (trimmedDescription.length < 20 ||
        trimmedDescription.length > 1000) {
      errors[descriptionField] = 'Kronologi harus 20–1.000 karakter.';
    }

    try {
      _imagePickerService.validatePhotos(photos);
    } on PhotoValidationException catch (error) {
      errors[photosField] = _photoErrorMessage(error.message);
    }

    if (coordinates == null || !coordinates.isValid) {
      errors[coordinatesField] = 'Ambil lokasi GPS yang valid sebelum lanjut.';
    }

    return Map.unmodifiable(errors);
  }

  String _photoErrorMessage(String message) {
    if (message.contains('required')) {
      return 'Pilih minimal satu foto laporan.';
    }
    if (message.contains('Maximum')) {
      return 'Maksimal lima foto laporan.';
    }
    if (message.contains('5 MB')) {
      return 'Ukuran setiap foto maksimal 5 MB.';
    }
    return 'Foto harus JPG, JPEG, atau PNG yang valid.';
  }
}
