import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/map/data/report_map_repository.dart';
import 'package:bhabin_radar/features/map/models/map_report_point.dart';
import 'package:bhabin_radar/features/map/presentation/providers/report_map_provider.dart';
import 'package:bhabin_radar/features/map/presentation/screens/report_map_screen.dart';

void main() {
  const validPoint = MapReportPoint(
    reportNumber: 'BR-20261217-0001',
    title: 'Lampu jalan mati',
    category: 'Infrastruktur',
    status: 'Diverifikasi',
    regionId: 'ADMIN_BALI_1',
    latitude: -8.65,
    longitude: 115.21,
  );

  testWidgets('shows loading state while report map loads', (tester) async {
    final provider = ReportMapProvider(
      repository: _PendingRepository(),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReportMapScreen(
          provider: provider,
          tileProvider: _FailingTileProvider(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('report-map-loading')), findsOneWidget);
  });

  testWidgets('shows empty state', (tester) async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(points: const []),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReportMapScreen(
          provider: provider,
          tileProvider: _FailingTileProvider(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('report-map-empty')), findsOneWidget);
  });

  testWidgets('shows connection error and retry action', (tester) async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(
          failure: const ReportMapDataException(
            type: ReportMapDataErrorType.connection,
            message: 'Koneksi peta gagal.',
          ),
        ),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReportMapScreen(
          provider: provider,
          tileProvider: _FailingTileProvider(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('report-map-error')), findsOneWidget);
    expect(find.text('Koneksi peta gagal.'), findsOneWidget);
    expect(find.byKey(const Key('report-map-retry')), findsOneWidget);
  });

  testWidgets('marker tap displays report summary', (tester) async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(points: const [validPoint]),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReportMapScreen(
          provider: provider,
          tileProvider: _FailingTileProvider(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('report-map-loaded')), findsOneWidget);
    expect(
      find.byKey(const Key('map-marker-BR-20261217-0001')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('map-marker-BR-20261217-0001')));
    await tester.pump();

    expect(
      find.byKey(const Key('report-map-selected-summary')),
      findsOneWidget,
    );
    expect(find.text('BR-20261217-0001 - Lampu jalan mati'), findsOneWidget);
  });

  testWidgets('shows tile failure banner and retry action', (tester) async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(points: const [validPoint]),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReportMapScreen(
          provider: provider,
          tileProvider: _FailingTileProvider(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('report-map-tile-error')), findsOneWidget);
    expect(
      find.text('Tile peta gagal dimuat. Periksa koneksi lalu coba lagi.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('report-map-tile-retry')), findsOneWidget);
  });
}

class _PendingRepository implements ReportMapRepository {
  final Completer<List<MapReportPoint>> _completer =
      Completer<List<MapReportPoint>>();

  @override
  Future<List<MapReportPoint>> fetchForAdminRegion(String adminRegionId) =>
      _completer.future;
}

class _FailingTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      _FailingImageProvider();
}

class _FailingImageProvider extends ImageProvider<_FailingImageProvider> {
  @override
  Future<_FailingImageProvider> obtainKey(ImageConfiguration configuration) =>
      Future<_FailingImageProvider>.value(this);

  @override
  ImageStreamCompleter loadImage(
    _FailingImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(Exception('Tile failed')),
  );
}
