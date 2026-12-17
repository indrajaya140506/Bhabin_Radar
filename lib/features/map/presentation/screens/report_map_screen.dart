import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../models/map_report_point.dart';
import '../providers/report_map_provider.dart';

class ReportMapScreen extends StatefulWidget {
  const ReportMapScreen({
    super.key,
    required this.provider,
    this.tileProvider,
    this.showAppBar = true,
  });

  final ReportMapProvider provider;
  final TileProvider? tileProvider;
  final bool showAppBar;

  @override
  State<ReportMapScreen> createState() => _ReportMapScreenState();
}

class _ReportMapScreenState extends State<ReportMapScreen> {
  final StreamController<void> _tileResetController = StreamController<void>();
  bool _tileError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.provider.load();
    });
  }

  @override
  void dispose() {
    _tileResetController.close();
    super.dispose();
  }

  void _handleTileError() {
    if (!mounted || _tileError) {
      return;
    }
    setState(() {
      _tileError = true;
    });
  }

  void _retryTiles() {
    if (!mounted) {
      return;
    }
    setState(() {
      _tileError = false;
    });
    _tileResetController.add(null);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReportMapProvider>.value(
      value: widget.provider,
      child: Scaffold(
        appBar: widget.showAppBar
            ? AppBar(title: const Text('Peta Lokasi Laporan'))
            : null,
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
                return _ReportMapContent(
                  provider: provider,
                  tileProvider: widget.tileProvider,
                  tileResetStream: _tileResetController.stream,
                  tileError: _tileError,
                  onTileError: _handleTileError,
                  onRetryTiles: _retryTiles,
                );
            }
          },
        ),
      ),
    );
  }
}

class _ReportMapContent extends StatelessWidget {
  const _ReportMapContent({
    required this.provider,
    required this.tileProvider,
    required this.tileResetStream,
    required this.tileError,
    required this.onTileError,
    required this.onRetryTiles,
  });

  final ReportMapProvider provider;
  final TileProvider? tileProvider;
  final Stream<void> tileResetStream;
  final bool tileError;
  final VoidCallback onTileError;
  final VoidCallback onRetryTiles;

  @override
  Widget build(BuildContext context) {
    final coordinates = provider.points
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList(growable: false);
    return Column(
      children: [
        Expanded(
          child: Stack(
            key: const Key('report-map-loaded'),
            children: [
              Positioned.fill(
                child: FlutterMap(
                  options: MapOptions(
                    initialCameraFit: CameraFit.coordinates(
                      coordinates: coordinates,
                      padding: const EdgeInsets.all(48),
                      maxZoom: 15,
                    ),
                    minZoom: 3,
                    maxZoom: 19,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.indrajaya.bhabin_radar',
                      maxNativeZoom: 19,
                      reset: tileResetStream,
                      tileProvider: tileProvider,
                      errorTileCallback: (_, _, _) => onTileError(),
                    ),
                    MarkerLayer(
                      markers: [
                        for (final point in provider.points)
                          Marker(
                            point: LatLng(point.latitude, point.longitude),
                            width: 48,
                            height: 48,
                            child: Semantics(
                              button: true,
                              label: 'Titik laporan ${point.reportNumber}',
                              child: IconButton(
                                key: Key('map-marker-${point.reportNumber}'),
                                onPressed: () => provider.selectPoint(point),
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
                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                      showFlutterMapPrefix: false,
                    ),
                  ],
                ),
              ),
              if (tileError)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Material(
                    key: const Key('report-map-tile-error'),
                    color: Theme.of(context).colorScheme.errorContainer,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tile peta gagal dimuat. Periksa koneksi lalu coba lagi.',
                            style: TextTheme.of(context).bodyMedium?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onErrorContainer,
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              key: const Key('report-map-tile-retry'),
                              onPressed: onRetryTiles,
                              child: const Text('Coba Lagi'),
                            ),
                          ),
                        ],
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
}

class _SelectedReportSummary extends StatelessWidget {
  const _SelectedReportSummary({required this.point, required this.onClose});

  final MapReportPoint point;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('report-map-selected-summary'),
      margin: const EdgeInsets.all(12),
      child: ListTile(
        title: Text('${point.reportNumber} - ${point.title}'),
        subtitle: Text('${point.category} • ${point.status}'),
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
