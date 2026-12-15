enum ProfileRole { user, admin }

class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.photoUrl,
    required this.regionId,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final ProfileRole role;
  final String? photoUrl;
  final String? regionId;

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    required String authEmail,
  }) {
    final role = switch (json['role']) {
      'user' => ProfileRole.user,
      'admin' => ProfileRole.admin,
      _ => throw const FormatException('Unknown profile role'),
    };
    final regionId = _optionalString(json, 'region_id');
    if (role == ProfileRole.admin &&
        (regionId == null || regionId.trim().isEmpty)) {
      throw const FormatException('Admin profile is missing region_id');
    }

    return Profile(
      id: _requiredString(json, 'id'),
      fullName: _requiredString(json, 'full_name'),
      email: authEmail,
      phone: _optionalString(json, 'phone'),
      role: role,
      photoUrl: _optionalString(json, 'photo_url'),
      regionId: regionId,
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing or invalid profile field: $key');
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
    throw FormatException('Invalid profile field: $key');
  }
}
