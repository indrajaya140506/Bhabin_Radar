import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

enum PhotoSelectionStatus { selected, cancelled, error }

class PickedPhoto {
  const PickedPhoto({
    required this.path,
    required this.sizeBytes,
    this.mimeType,
    this.bytes,
  });

  final String path;
  final int sizeBytes;
  final String? mimeType;
  final Uint8List? bytes;
}

class PhotoSelectionResult {
  const PhotoSelectionResult.selected(this.photo)
    : status = PhotoSelectionStatus.selected,
      message = null;

  const PhotoSelectionResult.cancelled()
    : status = PhotoSelectionStatus.cancelled,
      photo = null,
      message = null;

  const PhotoSelectionResult.error(this.message)
    : status = PhotoSelectionStatus.error,
      photo = null;

  final PhotoSelectionStatus status;
  final PickedPhoto? photo;
  final String? message;
}

abstract class ImagePickerGateway {
  Future<PickedPhoto?> pickFromCamera();

  Future<PickedPhoto?> pickFromGallery();
}

class PluginImagePickerGateway implements ImagePickerGateway {
  PluginImagePickerGateway({ImagePicker? picker})
    : picker = picker ?? ImagePicker();

  final ImagePicker picker;

  @override
  Future<PickedPhoto?> pickFromCamera() {
    return _pick(ImageSource.camera);
  }

  @override
  Future<PickedPhoto?> pickFromGallery() {
    return _pick(ImageSource.gallery);
  }

  Future<PickedPhoto?> _pick(ImageSource source) async {
    try {
      final file = await picker.pickImage(
        source: source,
        requestFullMetadata: false,
      );
      if (file == null) {
        return null;
      }

      return PickedPhoto(
        path: file.path,
        sizeBytes: await file.length(),
        mimeType: file.mimeType,
        bytes: await file.readAsBytes(),
      );
    } on PlatformException catch (error) {
      throw ImagePickerServiceException(error.code);
    } on Exception {
      throw const ImagePickerServiceException('photo_selection_failed');
    }
  }
}

class ImagePickerService {
  ImagePickerService({ImagePickerGateway? gateway})
    : gateway = gateway ?? PluginImagePickerGateway();

  static const int maxPhotoCount = 5;
  static const int maxPhotoSizeBytes = 5 * 1024 * 1024;

  final ImagePickerGateway gateway;

  Future<PhotoSelectionResult> pick(PhotoSource source) async {
    try {
      final photo = source == PhotoSource.camera
          ? await gateway.pickFromCamera()
          : await gateway.pickFromGallery();
      if (photo == null) {
        return const PhotoSelectionResult.cancelled();
      }

      validatePhoto(photo);
      return PhotoSelectionResult.selected(photo);
    } on PhotoValidationException catch (error) {
      return PhotoSelectionResult.error(error.message);
    } on ImagePickerServiceException catch (error) {
      return PhotoSelectionResult.error(error.message);
    }
  }

  void validatePhoto(PickedPhoto photo) {
    if (photo.path.trim().isEmpty) {
      throw const PhotoValidationException(
        'The selected photo path is missing.',
      );
    }
    if (photo.sizeBytes < 0) {
      throw const PhotoValidationException(
        'The selected photo size is invalid.',
      );
    }
    if (photo.sizeBytes > maxPhotoSizeBytes) {
      throw const PhotoValidationException(
        'Each photo must be 5 MB or smaller.',
      );
    }

    final normalizedMime = photo.mimeType
        ?.trim()
        .toLowerCase()
        .split(';')
        .first;
    final extension = _extension(photo.path);
    final supportedExtension =
        extension == '.jpg' || extension == '.jpeg' || extension == '.png';
    final supportedMime =
        normalizedMime == 'image/jpeg' || normalizedMime == 'image/png';

    final hasExtension = extension.isNotEmpty;
    final hasMimeType = normalizedMime != null && normalizedMime.isNotEmpty;
    if ((hasExtension && !supportedExtension) ||
        (hasMimeType && !supportedMime) ||
        (!supportedExtension && !supportedMime)) {
      throw const PhotoValidationException(
        'Only JPG, JPEG, or PNG photos are accepted.',
      );
    }
  }

  void validatePhotos(List<PickedPhoto> photos) {
    if (photos.isEmpty) {
      throw const PhotoValidationException('At least one photo is required.');
    }
    if (photos.length > maxPhotoCount) {
      throw const PhotoValidationException('Maximum five photos are allowed.');
    }
    for (final photo in photos) {
      validatePhoto(photo);
    }
  }

  String _extension(String path) {
    final fileName = path.replaceAll('\\', '/').split('/').last;
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex < 0) {
      return '';
    }
    return fileName.substring(dotIndex).toLowerCase();
  }
}

class PhotoValidationException implements Exception {
  const PhotoValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ImagePickerServiceException implements Exception {
  const ImagePickerServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
