import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/map/data/report_map_repository.dart';
import 'package:bhabin_radar/features/map/models/map_report_point.dart';
import 'package:bhabin_radar/features/map/presentation/providers/report_map_provider.dart';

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

  test('provider loads only points returned for Admin region', () async {
    final repository = ReportMapRepositoryImpl(
      dataSource: InMemoryReportMapDataSource(
        points: const [
          validPoint,
          MapReportPoint(
            reportNumber: 'BR-OTHER',
            title: 'Laporan wilayah lain',
            category: 'Umum',
            status: 'Menunggu Verifikasi',
            regionId: 'ADMIN_BALI_2',
            latitude: -8.50,
            longitude: 115.12,
          ),
        ],
      ),
    );
    final provider = ReportMapProvider(
      repository: repository,
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await provider.load();

    expect(provider.state, ReportMapState.loaded);
    expect(provider.points, hasLength(1));
    expect(provider.points.first.reportNumber, 'BR-20261217-0001');
  });

  test('provider exposes empty state', () async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(points: const []),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await provider.load();

    expect(provider.state, ReportMapState.empty);
  });

  test('provider exposes connection error state', () async {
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

    await provider.load();

    expect(provider.state, ReportMapState.error);
    expect(provider.errorMessage, 'Koneksi peta gagal.');
  });

  test('provider exposes invalid data error state', () async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(
          points: const [
            MapReportPoint(
              reportNumber: 'BR-INVALID',
              title: 'Koordinat tidak valid',
              category: 'Umum',
              status: 'Menunggu Verifikasi',
              regionId: 'ADMIN_BALI_1',
              latitude: 0,
              longitude: 0,
            ),
          ],
        ),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await provider.load();

    expect(provider.state, ReportMapState.error);
    expect(provider.errorMessage, contains('data titik laporan'));
  });

  test('provider selects and clears a report point', () async {
    final provider = ReportMapProvider(
      repository: ReportMapRepositoryImpl(
        dataSource: InMemoryReportMapDataSource(points: const [validPoint]),
      ),
      adminRegionId: 'ADMIN_BALI_1',
    );
    addTearDown(provider.dispose);

    await provider.load();
    provider.selectPoint(validPoint);

    expect(provider.selectedPoint, validPoint);

    provider.clearSelection();

    expect(provider.selectedPoint, isNull);
  });
}
