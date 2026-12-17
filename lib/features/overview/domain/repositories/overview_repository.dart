import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';

abstract interface class OverviewRepository {
  Future<Either<Failure, OverviewStats>> getOverview();
}
