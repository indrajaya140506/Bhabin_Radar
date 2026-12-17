import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart' as image_picker;

enum PhotoSource { camera, gallery }

enum PhotoSelectionStatus { selected, cancelled, error }

class PickedPhoto {
  const PickedPhoto({
    required this.path,
    required this.sizeBytes,
    this.mimeType,
    this.bytes,
    this.name,
  });

  final String path;
  final int sizeBytes;
  final String? mimeType;
  final Uint8List? bytes;
  final String? name;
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
  PluginImagePickerGateway({image_picker.ImagePicker? picker})
    : _picker = picker ?? image_picker.ImagePicker();

  final image_picker.ImagePicker _picker;

  @override
  Future<PickedPhoto?> pickFromCamera() =>
      _pick(image_picker.ImageSource.camera);

  @override
  Future<PickedPhoto?> pickFromGallery() =>
      _pick(image_picker.ImageSource.gallery);

  Future<PickedPhoto?> _pick(image_picker.ImageSource source) async {
    try {
      final result = await _picker.pickImage(source: source);
      if (result == null) {
        return null;
      }

      final bytes = await result.readAsBytes();
      final sizeBytes = bytes.isNotEmpty ? bytes.length : await result.length();
      return PickedPhoto(
        path: result.path,
        sizeBytes: sizeBytes,
        mimeType: result.mimeType,
        bytes: bytes,
        name: result.name.isNotEmpty ? result.name : null,
      );
    } on MissingPluginException catch (error, stackTrace) {
      debugPrint('Image picker MissingPluginException: $error\n$stackTrace');
      throw const ImagePickerServiceException(
        'Camera and gallery handler is not available on this device.',
      );
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Image picker PlatformException: $error\n$stackTrace');
      final message = error.message?.trim();
      throw ImagePickerServiceException(
        message == null || message.isEmpty
            ? 'The photo could not be selected.'
            : message,
      );
    } catch (error, stackTrace) {
      debugPrint('Image picker error: $error\n$stackTrace');
      throw const ImagePickerServiceException(
        'The photo could not be selected.',
      );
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
    final extensionSource =
        (photo.name != null && photo.name!.trim().isNotEmpty)
        ? photo.name!
        : photo.path;
    final extension = _extension(extensionSource);
    final isWebBlobWithoutExtension =
        extension.isEmpty && (kIsWeb || photo.path.startsWith('blob:'));
    final supportedExtension =
        extension == '.jpg' ||
        extension == '.jpeg' ||
        extension == '.png' ||
        (isWebBlobWithoutExtension &&
            (normalizedMime == 'image/jpeg' || normalizedMime == 'image/png'));
    final supportedMime =
        normalizedMime == null ||
        normalizedMime == 'image/jpeg' ||
        normalizedMime == 'image/png';

    if (!supportedExtension || !supportedMime) {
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
