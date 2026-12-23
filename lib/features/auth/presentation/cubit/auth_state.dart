import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';

enum AuthStatus {
  /// Restoring the session on startup; the guard shows a loader.
  checking,

  /// No session; the guard shows the login screen.
  unauthenticated,

  /// Signed in with `is_admin = true`; the shell is reachable.
  admin,

  /// Signed in as a regular customer; the guard shows the
  /// not-authorized screen and the shell is never built.
  nonAdmin,

  /// Guest demo: no account at all, the shell runs on in-memory
  /// sample data only (see DemoSession). Never persisted.
  demo,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.checking,
    this.profile,
    this.isSubmitting = false,
    this.failure,
  });

  final AuthStatus status;
  final AdminProfile? profile;
  final bool isSubmitting;

  /// Last sign-in failure, for the login form to display. Cleared on
  /// the next attempt.
  final Failure? failure;

  AuthState copyWith({
    AuthStatus? status,
    AdminProfile? profile,
    bool? isSubmitting,
    Failure? failure,
    bool clearProfile = false,
    bool clearFailure = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      profile: clearProfile ? null : (profile ?? this.profile),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, profile, isSubmitting, failure];
}
