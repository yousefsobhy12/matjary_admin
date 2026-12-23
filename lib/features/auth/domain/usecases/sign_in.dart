import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, AdminProfile>> call({
    required String email,
    required String password,
    bool rememberMe = true,
  }) {
    return _repository.signIn(
      email: email.trim(),
      password: password,
      rememberMe: rememberMe,
    );
  }
}
