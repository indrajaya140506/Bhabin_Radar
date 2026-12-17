import 'dart:typed_data';

import 'package:bhabin_radar/core/services/image_picker_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' as image_picker;

class _FakePlatformImagePicker extends image_picker.ImagePicker {
  _FakePlatformImagePicker({this.cameraPhoto, this.galleryPhoto});

  final image_picker.XFile? cameraPhoto;
  final image_picker.XFile? galleryPhoto;
  final List<image_picker.ImageSource> requestedSources = [];

  @override
  Future<image_picker.XFile?> pickImage({
    required image_picker.ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    image_picker.CameraDevice preferredCameraDevice =
        image_picker.CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    requestedSources.add(source);
    return source == image_picker.ImageSource.camera
        ? cameraPhoto
        : galleryPhoto;
  }
}

class FakeImagePickerGateway implements ImagePickerGateway {
  FakeImagePickerGateway({this.cameraPhoto, this.galleryPhoto});

  PickedPhoto? cameraPhoto;
  PickedPhoto? galleryPhoto;

  @override
  Future<PickedPhoto?> pickFromCamera() async => cameraPhoto;

  @override
  Future<PickedPhoto?> pickFromGallery() async => galleryPhoto;
}

void main() {
  const validPhoto = PickedPhoto(
    path: '/photos/report.jpg',
    sizeBytes: 1024,
    mimeType: 'image/jpeg',
  );

  test('accepts JPG, JPEG, and PNG within 5 MB', () {
    final service = ImagePickerService(gateway: FakeImagePickerGateway());

    service.validatePhoto(validPhoto);
    service.validatePhoto(
      const PickedPhoto(
        path: 'report.JPEG',
        sizeBytes: 5 * 1024 * 1024,
        mimeType: 'image/jpeg',
      ),
    );
    service.validatePhoto(
      const PickedPhoto(
        path: 'report.png',
        sizeBytes: 1024,
        mimeType: 'image/png',
      ),
    );
  });

  test('accepts web blob path when filename or mimeType is JPG/PNG', () {
    final service = ImagePickerService(gateway: FakeImagePickerGateway());

    service.validatePhoto(
      PickedPhoto(
        path: 'blob:http://localhost:8080/1234-5678',
        name: 'bukti.jpg',
        sizeBytes: 1024,
        mimeType: 'image/jpeg',
        bytes: Uint8List(1024),
      ),
    );
    service.validatePhoto(
      PickedPhoto(
        path: 'blob:http://localhost:8080/9999-0000',
        sizeBytes: 1024,
        mimeType: 'image/png',
        bytes: Uint8List(1024),
      ),
    );
  });

  test('rejects unsupported format', () {
    final service = ImagePickerService(gateway: FakeImagePickerGateway());

    expect(
      () => service.validatePhoto(
        const PickedPhoto(
          path: 'report.webp',
          sizeBytes: 1024,
          mimeType: 'image/webp',
        ),
      ),
      throwsA(isA<PhotoValidationException>()),
    );
  });

  test('rejects photo larger than 5 MB', () {
    final service = ImagePickerService(gateway: FakeImagePickerGateway());

    expect(
      () => service.validatePhoto(
        const PickedPhoto(
          path: 'report.jpg',
          sizeBytes: 5 * 1024 * 1024 + 1,
          mimeType: 'image/jpeg',
        ),
      ),
      throwsA(isA<PhotoValidationException>()),
    );
  });

  test('requires at least one photo and rejects more than five', () {
    final service = ImagePickerService(gateway: FakeImagePickerGateway());

    expect(
      () => service.validatePhotos(const []),
      throwsA(isA<PhotoValidationException>()),
    );
    expect(
      () => service.validatePhotos(const [
        validPhoto,
        validPhoto,
        validPhoto,
        validPhoto,
        validPhoto,
        validPhoto,
      ]),
      throwsA(isA<PhotoValidationException>()),
    );
  });

  test('camera selection returns selected photo', () async {
    final gateway = FakeImagePickerGateway(cameraPhoto: validPhoto);
    final service = ImagePickerService(gateway: gateway);

    final result = await service.pick(PhotoSource.camera);

    expect(result.status, PhotoSelectionStatus.selected);
    expect(result.photo, validPhoto);
  });

  test('gallery cancellation is explicit', () async {
    final service = ImagePickerService(gateway: FakeImagePickerGateway());

    final result = await service.pick(PhotoSource.gallery);

    expect(result.status, PhotoSelectionStatus.cancelled);
  });

  test(
    'plugin gateway maps camera and gallery images into picked photos',
    () async {
      final picker = _FakePlatformImagePicker(
        cameraPhoto: image_picker.XFile.fromData(
          Uint8List(1024),
          path: '/photos/camera.jpg',
          mimeType: 'image/jpeg',
        ),
        galleryPhoto: image_picker.XFile.fromData(
          Uint8List(2048),
          path: '/photos/gallery.png',
          mimeType: 'image/png',
        ),
      );
      final service = ImagePickerService(
        gateway: PluginImagePickerGateway(picker: picker),
      );

      final cameraResult = await service.pick(PhotoSource.camera);
      final galleryResult = await service.pick(PhotoSource.gallery);

      expect(picker.requestedSources, [
        image_picker.ImageSource.camera,
        image_picker.ImageSource.gallery,
      ]);
      expect(cameraResult.status, PhotoSelectionStatus.selected);
      expect(cameraResult.photo?.path, '/photos/camera.jpg');
      expect(cameraResult.photo?.sizeBytes, 1024);
      expect(cameraResult.photo?.mimeType, 'image/jpeg');
      expect(galleryResult.status, PhotoSelectionStatus.selected);
      expect(galleryResult.photo?.path, '/photos/gallery.png');
      expect(galleryResult.photo?.sizeBytes, 2048);
      expect(galleryResult.photo?.mimeType, 'image/png');
    },
  );

  test('gateway error is returned without success-shaped data', () async {
    final service = ImagePickerService(gateway: _ErrorImagePickerGateway());

    final result = await service.pick(PhotoSource.camera);

    expect(result.status, PhotoSelectionStatus.error);
    expect(result.photo, isNull);
  });
}

class _ErrorImagePickerGateway implements ImagePickerGateway {
  @override
  Future<PickedPhoto?> pickFromCamera() async {
    throw const ImagePickerServiceException('Device camera is unavailable.');
  }

  @override
  Future<PickedPhoto?> pickFromGallery() async {
    throw const ImagePickerServiceException('Device gallery is unavailable.');
  }
}
