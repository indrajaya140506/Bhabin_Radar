class MapReportPoint {
  const MapReportPoint({
    required this.reportNumber,
    required this.title,
    required this.category,
    required this.status,
    required this.regionId,
    required this.latitude,
    required this.longitude,
  });

  final String reportNumber;
  final String title;
  final String category;
  final String status;
  final String regionId;
  final double latitude;
  final double longitude;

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
}
