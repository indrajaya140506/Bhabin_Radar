import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bounds = _coordinateBounds(provider.points);
              return Stack(
                key: const Key('report-map-loaded'),
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _MapGridPainter()),
                  ),
                  for (final point in provider.points)
                    _Marker(
                      point: point,
                      bounds: bounds,
                      canvasWidth: constraints.maxWidth,
                      canvasHeight: constraints.maxHeight,
                      selected: identical(provider.selectedPoint, point),
                      onSelected: () => provider.selectPoint(point),
                    ),
                  const Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: Text(
                      'Peta dasar belum aktif. Titik ditampilkan berdasarkan koordinat sampai provider tile disetujui.',
                      key: Key('report-map-attribution'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              );
            },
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

  _CoordinateBounds _coordinateBounds(List<MapReportPoint> points) {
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
    return _CoordinateBounds(
      minLatitude: minLatitude,
      maxLatitude: maxLatitude,
      minLongitude: minLongitude,
      maxLongitude: maxLongitude,
    );
  }
}

class _CoordinateBounds {
  const _CoordinateBounds({
    required this.minLatitude,
    required this.maxLatitude,
    required this.minLongitude,
    required this.maxLongitude,
  });

  final double minLatitude;
  final double maxLatitude;
  final double minLongitude;
  final double maxLongitude;
}

class _Marker extends StatelessWidget {
  const _Marker({
    required this.point,
    required this.bounds,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.selected,
    required this.onSelected,
  });

  final MapReportPoint point;
  final _CoordinateBounds bounds;
  final double canvasWidth;
  final double canvasHeight;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final xRatio = _normalize(
      point.longitude,
      bounds.minLongitude,
      bounds.maxLongitude,
    );
    final yRatio = _normalize(
      point.latitude,
      bounds.minLatitude,
      bounds.maxLatitude,
    );
    final left = (canvasWidth - 40) * xRatio;
    final top = (canvasHeight - 40) * (1 - yRatio);
    final maxLeft = canvasWidth - 40;
    final maxTop = canvasHeight - 40;
    final safeLeft = left < 0
        ? 0.0
        : left > maxLeft
        ? maxLeft
        : left;
    final safeTop = top < 0
        ? 0.0
        : top > maxTop
        ? maxTop
        : top;

    return Positioned(
      left: safeLeft,
      top: safeTop,
      child: Semantics(
        button: true,
        label: 'Titik laporan ${point.reportNumber}',
        child: IconButton(
          key: Key('map-marker-${point.reportNumber}'),
          onPressed: onSelected,
          icon: Icon(
            Icons.location_on,
            color: selected ? Colors.red : Colors.blue,
            size: 40,
          ),
          tooltip: point.reportNumber,
        ),
      ),
    );
  }

  double _normalize(double value, double min, double max) {
    if (max == min) {
      return 0.5;
    }
    final result = (value - min) / (max - min);
    if (result < 0) {
      return 0;
    }
    if (result > 1) {
      return 1;
    }
    return result;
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

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = Colors.grey.shade50
        ..style = PaintingStyle.fill,
    );
    for (var x = 0.0; x <= size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
