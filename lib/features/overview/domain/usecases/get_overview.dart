import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';

class GetOverview {
  const GetOverview(this._repository);

  final OverviewRepository _repository;

  Future<Either<Failure, OverviewStats>> call() => _repository.getOverview();
}
