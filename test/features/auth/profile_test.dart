import 'package:flutter_test/flutter_test.dart';

import 'package:bhabin_radar/features/auth/models/profile.dart';

void main() {
  group('Profile.fromJson', () {
    test('uses region_id and ignores the legacy wilayah_tugas field', () {
      final profile = Profile.fromJson({
        'id': 'admin-id',
        'full_name': 'Test Admin',
        'role': 'admin',
        'region_id': 'REGION-001',
        'wilayah_tugas': 'legacy-region-label',
      }, authEmail: 'admin@example.com');

      expect(profile.regionId, 'REGION-001');
    });

    test('does not use wilayah_tugas when an Admin region_id is missing', () {
      expect(
        () => Profile.fromJson({
          'id': 'admin-id',
          'full_name': 'Test Admin',
          'role': 'admin',
          'wilayah_tugas': 'legacy-region-label',
        }, authEmail: 'admin@example.com'),
        throwsFormatException,
      );
    });

    test('allows a User profile without a region_id', () {
      final profile = Profile.fromJson({
        'id': 'user-id',
        'full_name': 'Test User',
        'role': 'user',
      }, authEmail: 'user@example.com');

      expect(profile.regionId, isNull);
    });
  });
}
