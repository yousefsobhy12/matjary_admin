import 'package:equatable/equatable.dart';

/// What the login form prefills from the last successful sign-in:
/// the email and the remember-me choice. The password is never saved.
class RememberedLogin extends Equatable {
  const RememberedLogin({this.email, this.rememberMe = true});

  final String? email;

  /// Defaults to ON, matching the previous always-persistent session.
  final bool rememberMe;

  @override
  List<Object?> get props => [email, rememberMe];
}
