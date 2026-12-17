import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';

abstract interface class AuthRepository {
  /// The profile of the restored session, or `null` when signed out.
  Future<Either<Failure, AdminProfile?>> currentProfile();

  /// Signs in and returns the account's profile (admin or not -- the
  /// guard decides what a non-admin may see, which is nothing).
  Future<Either<Failure, AdminProfile>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> signOut();

  /// Emits whenever the underlying session ends (sign-out, expiry), so
  /// the guard can bounce back to the login screen.
  Stream<void> get sessionEnded;
}
