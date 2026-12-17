import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/map/config/map_tile_config.dart';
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
    locationName: 'Singaraja',
  );
  const secondPoint = MapReportPoint(
    reportNumber: 'BR-20261217-0002',
    title: 'Jalan rusak',
    category: 'Infrastruktur',
    status: 'Menunggu Verifikasi',
    regionId: 'ADMIN_BALI_1',
    latitude: -8.55,
    longitude: 115.10,
  );

  testWidgets('shows loading state while report map loads', (tester) async {
    final provider = ReportMapProvider(
      repository: _PendingRepository(),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ReportMapScreen(provider: provider)),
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
      MaterialApp(home: ReportMapScreen(provider: provider)),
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
      MaterialApp(home: ReportMapScreen(provider: provider)),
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
      MaterialApp(home: ReportMapScreen(provider: provider)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('report-map-loaded')), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(
      find.text(
        'Peta dasar belum aktif. Titik ditampilkan berdasarkan koordinat sampai provider tile disetujui.',
      ),
      findsNothing,
    );
    expect(
      find.byKey(const Key('map-marker-BR-20261217-0001')),
      findsOneWidget,
    );
    expect(find.byType(TileLayer), findsOneWidget);

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    final tileLayer = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(map.options.initialCenter.latitude, validPoint.latitude);
    expect(map.options.initialCenter.longitude, validPoint.longitude);
    expect(map.options.initialCameraFit, isNull);
    expect(tileLayer.urlTemplate, MapTileConfig.urlTemplate);
    expect(
      tileLayer.tileProvider.headers['User-Agent'],
      contains(MapTileConfig.userAgentPackageName),
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('report-map-attribution')),
        matching: find.byWidgetPredicate(
          (widget) => widget is IgnorePointer && widget.ignoring,
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('map-marker-BR-20261217-0001')));
    await tester.pump();

    expect(
      find.byKey(const Key('report-map-selected-summary')),
      findsOneWidget,
    );
    expect(find.text('BR-20261217-0001 - Lampu jalan mati'), findsOneWidget);
    expect(
      find.textContaining('Singaraja • -8.65000, 115.21000'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('report-map-clear-selection')));
    await tester.pump();
    expect(find.byKey(const Key('report-map-selected-summary')), findsNothing);
  });

  testWidgets('fits all report points with padding on the initial camera', (
    tester,
  ) async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(
          points: const [validPoint, secondPoint],
        ),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ReportMapScreen(provider: provider)),
    );
    await tester.pumpAndSettle();

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    final fit = map.options.initialCameraFit;
    expect(fit, isA<FitBounds>());
    final fitBounds = fit as FitBounds;
    final bounds = fitBounds.bounds;
    expect(
      bounds.northWest.latitude,
      greaterThanOrEqualTo(secondPoint.latitude),
    );
    expect(bounds.southEast.latitude, lessThanOrEqualTo(validPoint.latitude));
    expect(
      bounds.northWest.longitude,
      lessThanOrEqualTo(secondPoint.longitude),
    );
    expect(
      bounds.southEast.longitude,
      greaterThanOrEqualTo(validPoint.longitude),
    );
    expect(fitBounds.padding, const EdgeInsets.fromLTRB(56, 56, 56, 72));
  });
}

class _PendingRepository implements ReportMapRepository {
  final Completer<List<MapReportPoint>> _completer =
      Completer<List<MapReportPoint>>();

  @override
  Future<List<MapReportPoint>> fetchForAdminRegion(String adminRegionId) =>
      _completer.future;
}
