import 'package:flutter/foundation.dart';

import '../../data/report_map_repository.dart';
import '../../models/map_report_point.dart';

enum ReportMapState { loading, loaded, empty, error }

class ReportMapProvider extends ChangeNotifier {
  ReportMapProvider({required this.repository, required this.adminRegionId});

  final ReportMapRepository repository;
  final String adminRegionId;

  ReportMapState _state = ReportMapState.loading;
  List<MapReportPoint> _points = const [];
  MapReportPoint? _selectedPoint;
  String? _errorMessage;

  ReportMapState get state => _state;
  List<MapReportPoint> get points => _points;
  MapReportPoint? get selectedPoint => _selectedPoint;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == ReportMapState.loading;

  Future<void> load() async {
    _state = ReportMapState.loading;
    _selectedPoint = null;
    _errorMessage = null;
    notifyListeners();

    try {
      final points = await repository.fetchForAdminRegion(adminRegionId);
      _points = points;
      _selectedPoint = null;
      _state = points.isEmpty ? ReportMapState.empty : ReportMapState.loaded;
    } on ReportMapDataException catch (error) {
      _points = const [];
      _selectedPoint = null;
      _errorMessage = error.message;
      _state = ReportMapState.error;
    } catch (_) {
      _points = const [];
      _selectedPoint = null;
      _errorMessage = 'Data peta tidak dapat dimuat. Silakan coba lagi.';
      _state = ReportMapState.error;
    }
    notifyListeners();
  }

  void selectPoint(MapReportPoint point) {
    if (!_points.contains(point)) {
      return;
    }
    _selectedPoint = point;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPoint = null;
    notifyListeners();
  }
}
