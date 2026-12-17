import 'package:equatable/equatable.dart';

/// Typed failures returned by repositories as `Left` values (fpdart
/// `Either`), so the UI maps kinds to localized messages instead of
/// parsing exception text.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => [];
}

/// Email/password rejected by Supabase Auth.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure();
}

/// The request never reached the server (offline, DNS, timeout).
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Started without the Supabase dart-defines.
final class NotConfiguredFailure extends Failure {
  const NotConfiguredFailure();
}

/// Anything else; [message] is for logs, never shown raw to the user.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([this.message]);

  final String? message;

  @override
  List<Object?> get props => [message];
}
