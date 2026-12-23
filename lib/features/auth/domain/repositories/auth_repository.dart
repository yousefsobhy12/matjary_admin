import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/entities/remembered_login.dart';

abstract interface class AuthRepository {
  /// The profile of the restored session, or `null` when signed out.
  Future<Either<Failure, AdminProfile?>> currentProfile();

  /// Signs in and returns the account's profile (admin or not -- the
  /// guard decides what a non-admin may see, which is nothing).
  /// [rememberMe] ON keeps the session across browser restarts and
  /// prefills [email] next time; OFF keeps the session only for this
  /// browser session and forgets the email. The password itself is
  /// never stored either way.
  Future<Either<Failure, AdminProfile>> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  });

  /// Email + remember-me choice from the last successful sign-in,
  /// for prefilling the login form.
  Future<RememberedLogin> rememberedLogin();

  Future<Either<Failure, Unit>> signOut();

  /// Emits whenever the underlying session ends (sign-out, expiry), so
  /// the guard can bounce back to the login screen.
  Stream<void> get sessionEnded;
}
