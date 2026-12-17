import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bhabin_radar/core/permissions/device_permission_service.dart';
import 'package:bhabin_radar/core/services/image_picker_service.dart';
import 'package:bhabin_radar/core/services/location_service.dart';
import 'package:bhabin_radar/features/reports/data/report_submission_repository.dart';
import 'package:bhabin_radar/features/reports/models/report.dart';
import 'package:bhabin_radar/features/reports/models/report_update.dart';
import 'package:bhabin_radar/features/reports/presentation/providers/report_provider.dart';
import 'package:bhabin_radar/features/reports/presentation/screens/report_form_screen.dart';
import 'package:bhabin_radar/features/reports/presentation/screens/report_review_screen.dart';
import 'package:bhabin_radar/features/reports/presentation/validators/report_form_validator.dart';

class FakeImagePickerGateway implements ImagePickerGateway {
  FakeImagePickerGateway({this.photo});

  final PickedPhoto? photo;

  @override
  Future<PickedPhoto?> pickFromCamera() async => photo;

  @override
  Future<PickedPhoto?> pickFromGallery() async => photo;
}

class FakePermissionGateway implements PermissionGateway {
  @override
  Future<DevicePermissionStatus> checkPermission(
    DevicePermissionType type,
  ) async => DevicePermissionStatus.granted;

  @override
  Future<DevicePermissionStatus> requestPermission(
    DevicePermissionType type,
  ) async => DevicePermissionStatus.granted;
}

class FakeLocationGateway implements LocationGateway {
  FakeLocationGateway({
    this.coordinates = const Coordinates(
      latitude: -8.65,
      longitude: 115.216667,
    ),
  });

  final Coordinates? coordinates;

  @override
  Future<GpsAvailability> checkGpsAvailability() async =>
      GpsAvailability.available;

  @override
  Future<Coordinates?> getCurrentCoordinates() async => coordinates;
}

class FakeReportSubmissionRepository implements ReportSubmissionRepository {
  ReportSubmissionFailure? failure;
  Completer<Report>? pending;
  ReportSubmission? lastSubmission;
  int calls = 0;

  @override
  Future<Report> submit(ReportSubmission submission) {
    calls++;
    lastSubmission = submission;
    if (failure case final value?) {
      throw value;
    }
    if (pending case final value?) {
      return value.future;
    }
    return Future.value(_sampleReport());
  }
}

void main() {
  group('ReportFormValidator', () {
    const photo = PickedPhoto(
      path: r'C:\photos\evidence.jpg',
      sizeBytes: 1024,
      mimeType: 'image/jpeg',
    );
    const coordinates = Coordinates(latitude: -8.65, longitude: 115.216667);
    final validator = ReportFormValidator(
      imagePickerService: ImagePickerService(
        gateway: FakeImagePickerGateway(photo: photo),
      ),
    );

    Map<String, String> validate({
      String title = 'Judul laporan',
      String? category = 'Pencurian',
      String description =
          'Kronologi kejadian yang cukup panjang untuk laporan.',
      List<PickedPhoto> photos = const [photo],
      Coordinates? location = coordinates,
    }) {
      return validator.validate(
        title: title,
        category: category,
        description: description,
        photos: photos,
        coordinates: location,
      );
    }

    test('accepts inclusive title and chronology boundaries', () {
      expect(validate(title: '12345'), isEmpty);
      expect(validate(title: List.filled(100, 'x').join()), isEmpty);
      expect(validate(description: List.filled(20, 'x').join()), isEmpty);
      expect(validate(description: List.filled(1000, 'x').join()), isEmpty);
    });

    test('rejects empty and over-limit text and unlisted categories', () {
      expect(validate(title: '')[ReportFormValidator.titleField], isNotNull);
      expect(
        validate(
          title: List.filled(101, 'x').join(),
        )[ReportFormValidator.titleField],
        isNotNull,
      );
      expect(
        validate(category: null)[ReportFormValidator.categoryField],
        isNotNull,
      );
      expect(
        validate(
          description: List.filled(19, 'x').join(),
        )[ReportFormValidator.descriptionField],
        isNotNull,
      );
      expect(
        validate(
          description: List.filled(1001, 'x').join(),
        )[ReportFormValidator.descriptionField],
        isNotNull,
      );
    });

    test('rejects invalid text, category, photo, and GPS', () {
      final errors = validate(
        title: '1234',
        category: 'Kategori baru',
        description: 'terlalu pendek',
        photos: const [],
        location: const Coordinates(latitude: 0, longitude: 0),
      );

      expect(errors[ReportFormValidator.titleField], isNotNull);
      expect(errors[ReportFormValidator.categoryField], isNotNull);
      expect(errors[ReportFormValidator.descriptionField], isNotNull);
      expect(errors[ReportFormValidator.photosField], isNotNull);
      expect(errors[ReportFormValidator.coordinatesField], isNotNull);
    });

    group('Report models', () {
      test('round trips the existing reports and report_updates columns', () {
        final report = _sampleReport();
        expect(
          Report.fromJson(report.toJson()).reportNumber,
          report.reportNumber,
        );

        final reportUpdate = ReportUpdate(
          id: 'update-id',
          reportId: report.id,
          adminId: 'admin-id',
          status: 'Diverifikasi',
          notes: 'Laporan telah diperiksa.',
          evidenceUrl: null,
          createdAt: report.createdAt,
        );
        final decodedUpdate = ReportUpdate.fromJson(reportUpdate.toJson());
        expect(decodedUpdate.reportId, report.id);
        expect(decodedUpdate.notes, 'Laporan telah diperiksa.');
      });
    });

    test('rejects unsupported, oversized, and excess photos', () {
      final invalidPhoto = const PickedPhoto(
        path: '/photos/evidence.gif',
        sizeBytes: 1024,
      );
      final oversizedPhoto = const PickedPhoto(
        path: '/photos/evidence.jpg',
        sizeBytes: 5 * 1024 * 1024 + 1,
      );

      expect(
        validate(photos: [invalidPhoto])[ReportFormValidator.photosField],
        contains('JPG'),
      );
      expect(
        validate(photos: [oversizedPhoto])[ReportFormValidator.photosField],
        contains('5 MB'),
      );
      expect(
        validate(
          photos: List.filled(6, photo),
        )[ReportFormValidator.photosField],
        contains('lima'),
      );
    });

    test('rejects out-of-range coordinates', () {
      expect(
        validate(
          location: const Coordinates(latitude: 90.01, longitude: 0.1),
        )[ReportFormValidator.coordinatesField],
        isNotNull,
      );
      expect(
        validate(
          location: const Coordinates(latitude: -0.1, longitude: 180.01),
        )[ReportFormValidator.coordinatesField],
        isNotNull,
      );
    });
  });

  group('ReportProvider', () {
    test(
      'starts initial and blocks submit without required photo or GPS',
      () async {
        final repository = FakeReportSubmissionRepository();
        final provider = _createProvider(repository);
        _fillTextFields(provider);

        expect(provider.status, ReportProviderStatus.initial);
        await provider.submit();

        expect(provider.status, ReportProviderStatus.error);
        expect(provider.validationErrors, contains('photos'));
        expect(provider.validationErrors, contains('coordinates'));
        expect(repository.calls, 0);
      },
    );

    test(
      'loads T07 photo and GPS services and submits confirmed result',
      () async {
        final repository = FakeReportSubmissionRepository();
        final provider = _createProvider(repository);
        _fillTextFields(provider);
        await provider.pickPhoto(PhotoSource.gallery);
        await provider.acquireLocation();

        final pending = Completer<Report>();
        repository.pending = pending;
        final firstSubmit = provider.submit();
        expect(provider.status, ReportProviderStatus.loading);

        await provider.submit();
        expect(repository.calls, 1);
        expect(repository.lastSubmission?.photos, hasLength(1));
        expect(repository.lastSubmission?.coordinates.isValid, isTrue);

        pending.complete(_sampleReport());
        await firstSubmit;
        expect(provider.status, ReportProviderStatus.success);
        expect(provider.submittedReport?.reportNumber, 'BR-20261217-0001');
      },
    );

    test('exposes repository failure without reporting success', () async {
      final repository = FakeReportSubmissionRepository()
        ..failure = const ReportSubmissionFailure('Backend masih terblokir.');
      final provider = _createProvider(repository);
      await _makeDraftValid(provider);

      await provider.submit();

      expect(provider.status, ReportProviderStatus.error);
      expect(provider.errorMessage, 'Backend masih terblokir.');
      expect(provider.submittedReport, isNull);
    });
  });

  group('Report form and review screens', () {
    testWidgets('renders selected photo previews from bytes', (tester) async {
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
      );
      final provider = _createProvider(
        FakeReportSubmissionRepository(),
        photo: PickedPhoto(
          path: 'blob:https://localhost/test-photo',
          sizeBytes: bytes.length,
          mimeType: 'image/jpeg',
          bytes: bytes,
        ),
      );
      await _makeDraftValid(provider);

      await tester.pumpWidget(_providerApp(provider, const ReportFormScreen()));
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is MemoryImage,
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _providerApp(provider, const ReportReviewScreen()),
      );
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is MemoryImage,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows field-level validation on incomplete form', (
      tester,
    ) async {
      final provider = _createProvider(FakeReportSubmissionRepository());
      await tester.pumpWidget(_providerApp(provider, const ReportFormScreen()));

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('report-form-review-button')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('report-form-review-button')));
      await tester.pumpAndSettle();

      expect(find.text('Pilih minimal satu foto laporan.'), findsOneWidget);
      expect(
        find.text('Ambil lokasi GPS yang valid sebelum lanjut.'),
        findsOneWidget,
      );
    });

    testWidgets('validates form and advances to review without uploading', (
      tester,
    ) async {
      final repository = FakeReportSubmissionRepository();
      final provider = _createProvider(repository);
      await _makeDraftValid(provider);

      await tester.pumpWidget(_providerApp(provider, const ReportFormScreen()));
      expect(find.byKey(const ValueKey('report-form-screen')), findsOneWidget);
      expect(find.text('Buat Laporan'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('report-form-review-button')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('report-form-review-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ReportReviewScreen), findsOneWidget);
      expect(find.text('Judul laporan kejadian'), findsOneWidget);
      expect(find.text('Pencurian'), findsOneWidget);
      expect(
        find.text('Kronologi kejadian yang dijelaskan dengan lengkap.'),
        findsOneWidget,
      );
      expect(repository.calls, 0);
    });

    testWidgets('shows review submission error and keeps report unsent', (
      tester,
    ) async {
      final repository = FakeReportSubmissionRepository()
        ..failure = const ReportSubmissionFailure(
          'Pengiriman laporan masih menunggu keputusan backend.',
        );
      final provider = _createProvider(repository);
      await _makeDraftValid(provider);

      await tester.pumpWidget(
        _providerApp(provider, const ReportReviewScreen()),
      );
      await tester.tap(
        find.byKey(const ValueKey('report-review-submit-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Pengiriman laporan masih menunggu keputusan backend.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('report-review-success')), findsNothing);
      expect(repository.calls, 1);
    });

    testWidgets('shows loading while awaiting repository confirmation', (
      tester,
    ) async {
      final repository = FakeReportSubmissionRepository()
        ..pending = Completer<Report>();
      final provider = _createProvider(repository);
      await _makeDraftValid(provider);

      await tester.pumpWidget(
        _providerApp(provider, const ReportReviewScreen()),
      );
      await tester.tap(
        find.byKey(const ValueKey('report-review-submit-button')),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('report-review-submit-button')),
            )
            .onPressed,
        isNull,
      );

      repository.pending!.complete(_sampleReport());
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('report-review-success')),
        findsOneWidget,
      );
    });

    testWidgets('shows success only after repository confirms the report', (
      tester,
    ) async {
      final provider = _createProvider(FakeReportSubmissionRepository());
      await _makeDraftValid(provider);

      await tester.pumpWidget(
        _providerApp(provider, const ReportReviewScreen()),
      );
      await tester.tap(
        find.byKey(const ValueKey('report-review-submit-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Laporan berhasil dikirim.\n'
          'Nomor laporan: BR-20261217-0001',
        ),
        findsOneWidget,
      );
    });
  });
}

ReportProvider _createProvider(
  ReportSubmissionRepository repository, {
  PickedPhoto? photo,
}) {
  return ReportProvider(
    repository: repository,
    imagePickerService: ImagePickerService(
      gateway: FakeImagePickerGateway(
        photo:
            photo ??
            const PickedPhoto(
              path: '/test/evidence.jpg',
              sizeBytes: 2048,
              mimeType: 'image/jpeg',
            ),
      ),
    ),
    locationService: LocationService(
      gateway: FakeLocationGateway(),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(),
      ),
    ),
  );
}

void _fillTextFields(ReportProvider provider) {
  provider.updateTitle('Judul laporan kejadian');
  provider.updateCategory('Pencurian');
  provider.updateDescription(
    'Kronologi kejadian yang dijelaskan dengan lengkap.',
  );
}

Future<void> _makeDraftValid(ReportProvider provider) async {
  _fillTextFields(provider);
  await provider.pickPhoto(PhotoSource.gallery);
  await provider.acquireLocation();
}

Widget _providerApp(ReportProvider provider, Widget screen) {
  return ChangeNotifierProvider<ReportProvider>.value(
    value: provider,
    child: MaterialApp(home: screen),
  );
}

Report _sampleReport() {
  final createdAt = DateTime.utc(2026, 12, 17);
  return Report(
    id: 'report-id',
    reportNumber: 'BR-20261217-0001',
    reporterId: 'user-id',
    title: 'Judul laporan kejadian',
    category: 'Pencurian',
    description: 'Kronologi kejadian yang dijelaskan dengan lengkap.',
    imageUrl: 'reports/report-id/evidence.jpg',
    latitude: -8.65,
    longitude: 115.216667,
    locationName: null,
    regionId: null,
    status: 'Menunggu Verifikasi',
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}
