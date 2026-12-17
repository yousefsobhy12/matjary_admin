import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentProfile {
  const GetCurrentProfile(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, AdminProfile?>> call() {
    return _repository.currentProfile();
  }
}
