import 'package:equatable/equatable.dart';

/// The signed-in user's profile row, reduced to what the dashboard
/// needs. [isAdmin] mirrors `profiles.is_admin`; it is only ever set
/// manually in the Supabase SQL editor, never by any client.
class AdminProfile extends Equatable {
  const AdminProfile({
    required this.id,
    required this.email,
    required this.isAdmin,
    this.fullName,
  });

  final String id;
  final String email;
  final String? fullName;
  final bool isAdmin;

  @override
  List<Object?> get props => [id, email, fullName, isAdmin];
}
