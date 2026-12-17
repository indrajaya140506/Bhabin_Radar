class MapReportPoint {
  const MapReportPoint({
    required this.reportNumber,
    required this.title,
    required this.category,
    required this.status,
    required this.regionId,
    required this.latitude,
    required this.longitude,
    this.locationName,
  });

  final String reportNumber;
  final String title;
  final String category;
  final String status;
  final String regionId;
  final double latitude;
  final double longitude;
  final String? locationName;

  factory MapReportPoint.fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    if (latitude is! num || longitude is! num) {
      throw const FormatException('Invalid report coordinates');
    }

    return MapReportPoint(
      reportNumber: _requiredString(json, 'report_number'),
      title: _requiredString(json, 'title'),
      category: _requiredString(json, 'category'),
      status: _requiredString(json, 'status'),
      regionId: _requiredString(json, 'region_id'),
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      locationName: _optionalString(json, 'location_name'),
    );
  }

  bool get hasValidCoordinates {
    if (latitude.isNaN ||
        longitude.isNaN ||
        latitude.isInfinite ||
        longitude.isInfinite) {
      return false;
    }
    if (latitude == 0 && longitude == 0) {
      return false;
    }
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing or invalid report field: $key');
    }
    return value;
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException('Invalid report field: $key');
  }
}
