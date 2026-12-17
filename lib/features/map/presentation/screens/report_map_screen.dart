import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../config/map_tile_config.dart';
import '../../models/map_report_point.dart';
import '../providers/report_map_provider.dart';

class ReportMapScreen extends StatefulWidget {
  const ReportMapScreen({super.key, required this.provider});

  final ReportMapProvider provider;

  @override
  State<ReportMapScreen> createState() => _ReportMapScreenState();
}

class _ReportMapScreenState extends State<ReportMapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.provider.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReportMapProvider>.value(
      value: widget.provider,
      child: Scaffold(
        appBar: AppBar(title: const Text('Peta Lokasi Laporan')),
        body: Consumer<ReportMapProvider>(
          builder: (context, provider, _) {
            switch (provider.state) {
              case ReportMapState.loading:
                return const Center(
                  key: Key('report-map-loading'),
                  child: CircularProgressIndicator(),
                );
              case ReportMapState.empty:
                return const Center(
                  key: Key('report-map-empty'),
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Tidak ada laporan berwenang pada peta.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              case ReportMapState.error:
                return Center(
                  key: const Key('report-map-error'),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          provider.errorMessage ??
                              'Data peta tidak dapat dimuat.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          key: const Key('report-map-retry'),
                          onPressed: provider.load,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              case ReportMapState.loaded:
                return _ReportMapContent(provider: provider);
            }
          },
        ),
      ),
    );
  }
}

class _ReportMapContent extends StatelessWidget {
  const _ReportMapContent({required this.provider});

  final ReportMapProvider provider;

  @override
  Widget build(BuildContext context) {
    final points = provider.points;
    return Column(
      children: [
        Expanded(
          child: Stack(
            key: const Key('report-map-loaded'),
            children: [
              Positioned.fill(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(
                      points.first.latitude,
                      points.first.longitude,
                    ),
                    initialZoom: 13,
                    initialCameraFit: points.length > 1
                        ? _cameraFit(points)
                        : null,
                    backgroundGridOptions: null,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: MapTileConfig.urlTemplate,
                      userAgentPackageName: MapTileConfig.userAgentPackageName,
                    ),
                    MarkerLayer(
                      markers: [
                        for (final point in points)
                          Marker(
                            point: LatLng(point.latitude, point.longitude),
                            width: 48,
                            height: 48,
                            alignment: Alignment.topCenter,
                            child: Semantics(
                              button: true,
                              label: 'Titik laporan ${point.reportNumber}',
                              child: IconButton(
                                key: Key('map-marker-${point.reportNumber}'),
                                onPressed: () => provider.selectPoint(point),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 48,
                                  height: 48,
                                ),
                                icon: Icon(
                                  Icons.location_on,
                                  color:
                                      identical(provider.selectedPoint, point)
                                      ? Colors.red
                                      : Colors.blue,
                                  size: 40,
                                ),
                                tooltip: point.reportNumber,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 8,
                bottom: 8,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xEFFFFFFF),
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      child: Text(
                        '© OpenStreetMap contributors',
                        key: Key('report-map-attribution'),
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (provider.selectedPoint != null)
          _SelectedReportSummary(
            point: provider.selectedPoint!,
            onClose: provider.clearSelection,
          ),
      ],
    );
  }

  CameraFit _cameraFit(List<MapReportPoint> points) {
    var minLatitude = points.first.latitude;
    var maxLatitude = points.first.latitude;
    var minLongitude = points.first.longitude;
    var maxLongitude = points.first.longitude;

    for (final point in points.skip(1)) {
      if (point.latitude < minLatitude) {
        minLatitude = point.latitude;
      }
      if (point.latitude > maxLatitude) {
        maxLatitude = point.latitude;
      }
      if (point.longitude < minLongitude) {
        minLongitude = point.longitude;
      }
      if (point.longitude > maxLongitude) {
        maxLongitude = point.longitude;
      }
    }

    if (minLatitude == maxLatitude) {
      minLatitude = (minLatitude - 0.01).clamp(-90, 90).toDouble();
      maxLatitude = (maxLatitude + 0.01).clamp(-90, 90).toDouble();
    }
    if (minLongitude == maxLongitude) {
      minLongitude = (minLongitude - 0.01).clamp(-180, 180).toDouble();
      maxLongitude = (maxLongitude + 0.01).clamp(-180, 180).toDouble();
    }

    return CameraFit.bounds(
      bounds: LatLngBounds(
        LatLng(maxLatitude, minLongitude),
        LatLng(minLatitude, maxLongitude),
      ),
      padding: const EdgeInsets.fromLTRB(56, 56, 56, 72),
      maxZoom: 15,
    );
  }
}

class _SelectedReportSummary extends StatelessWidget {
  const _SelectedReportSummary({required this.point, required this.onClose});

  final MapReportPoint point;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final locationName = point.locationName?.trim();
    final locationDetails = locationName == null || locationName.isEmpty
        ? ''
        : '$locationName • ';
    return Card(
      key: const Key('report-map-selected-summary'),
      margin: const EdgeInsets.all(12),
      child: ListTile(
        title: Text('${point.reportNumber} - ${point.title}'),
        subtitle: Text(
          '${point.category} • ${point.status}\n'
          '$locationDetails'
          '${point.latitude.toStringAsFixed(5)}, '
          '${point.longitude.toStringAsFixed(5)}',
        ),
        trailing: IconButton(
          key: const Key('report-map-clear-selection'),
          onPressed: onClose,
          icon: const Icon(Icons.close),
          tooltip: 'Tutup ringkasan',
        ),
      ),
    );
  }
}
