import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/features/auth/data/models/admin_profile_model.dart';

void main() {
  group('AdminProfileModel.fromMap', () {
    test('parses an admin row', () {
      final profile = AdminProfileModel.fromMap({
        'id': 'u1',
        'full_name': 'Store Admin',
        'is_admin': true,
      }, email: 'admin@example.com');
      expect(profile.id, 'u1');
      expect(profile.email, 'admin@example.com');
      expect(profile.fullName, 'Store Admin');
      expect(profile.isAdmin, isTrue);
    });

    test('parses a regular customer row', () {
      final profile = AdminProfileModel.fromMap({
        'id': 'u2',
        'full_name': null,
        'is_admin': false,
      }, email: 'customer@example.com');
      expect(profile.isAdmin, isFalse);
      expect(profile.fullName, isNull);
    });

    test('missing or null is_admin defaults to false, never admin', () {
      expect(
        AdminProfileModel.fromMap({
          'id': 'u3',
          'full_name': 'No Flag',
        }, email: 'a@example.com').isAdmin,
        isFalse,
      );
      expect(
        AdminProfileModel.fromMap({
          'id': 'u4',
          'full_name': 'Null Flag',
          'is_admin': null,
        }, email: 'b@example.com').isAdmin,
        isFalse,
      );
    });
  });
}
