import 'package:bhabin_radar/core/services/image_picker_service.dart';
import 'package:flutter_test/flutter_test.dart';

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
