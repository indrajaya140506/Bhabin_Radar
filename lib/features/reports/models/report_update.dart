class ReportUpdate {
  const ReportUpdate({
    required this.id,
    required this.reportId,
    required this.adminId,
    required this.status,
    required this.notes,
    required this.evidenceUrl,
    required this.createdAt,
  });

  final String id;
  final String reportId;
  final String adminId;
  final String status;
  final String? notes;
  final String? evidenceUrl;
  final DateTime createdAt;

  factory ReportUpdate.fromJson(Map<String, dynamic> json) {
    return ReportUpdate(
      id: _requiredString(json, 'id'),
      reportId: _requiredString(json, 'report_id'),
      adminId: _requiredString(json, 'admin_id'),
      status: _requiredString(json, 'status'),
      notes: _optionalString(json, 'notes'),
      evidenceUrl: _optionalString(json, 'evidence_url'),
      createdAt: _requiredDateTime(json, 'created_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_id': reportId,
      'admin_id': adminId,
      'status': status,
      'notes': notes,
      'evidence_url': evidenceUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Field tindak lanjut tidak valid: $key');
  }
  return value;
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null || value is String) {
    return value as String?;
  }
  throw FormatException('Field tindak lanjut tidak valid: $key');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json['created_at'];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  throw FormatException('Tanggal tindak lanjut tidak valid: $key');
}
