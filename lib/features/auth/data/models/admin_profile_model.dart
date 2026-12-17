import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';

/// Parses a `profiles` row. A missing or null `is_admin` (for example
/// before the admin migration reaches an environment) parses as
/// `false`: never assume admin.
abstract final class AdminProfileModel {
  static AdminProfile fromMap(
    Map<String, dynamic> map, {
    required String email,
  }) {
    return AdminProfile(
      id: map['id'] as String,
      email: email,
      fullName: map['full_name'] as String?,
      isAdmin: map['is_admin'] == true,
    );
  }
}
