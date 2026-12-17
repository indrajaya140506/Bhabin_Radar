class Report {
  const Report({
    required this.id,
    required this.reportNumber,
    required this.reporterId,
    required this.title,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.regionId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String reportNumber;
  final String reporterId;
  final String title;
  final String category;
  final String description;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String? locationName;
  final String? regionId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: _requiredString(json, 'id'),
      reportNumber: _requiredString(json, 'report_number'),
      reporterId: _requiredString(json, 'reporter_id'),
      title: _requiredString(json, 'title'),
      category: _requiredString(json, 'category'),
      description: _requiredString(json, 'description'),
      imageUrl: _requiredString(json, 'image_url'),
      latitude: _requiredDouble(json, 'latitude'),
      longitude: _requiredDouble(json, 'longitude'),
      locationName: _optionalString(json, 'location_name'),
      regionId: _optionalString(json, 'region_id'),
      status: _requiredString(json, 'status'),
      createdAt: _requiredDateTime(json, 'created_at'),
      updatedAt: _requiredDateTime(json, 'updated_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_number': reportNumber,
      'reporter_id': reporterId,
      'title': title,
      'category': category,
      'description': description,
      'image_url': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
      'region_id': regionId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Field laporan tidak valid: $key');
  }
  return value;
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null || value is String) {
    return value as String?;
  }
  throw FormatException('Field laporan tidak valid: $key');
}

double _requiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Field koordinat tidak valid: $key');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  throw FormatException('Tanggal laporan tidak valid: $key');
}
