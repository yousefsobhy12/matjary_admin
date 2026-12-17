import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/overview/data/datasources/supabase_overview_data_source.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';

class OverviewRepositoryImpl implements OverviewRepository {
  OverviewRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines.
  final SupabaseOverviewDataSource? _dataSource;

  @override
  Future<Either<Failure, OverviewStats>> getOverview() async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await dataSource.fetchOverview());
    } catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('socket') ||
          text.contains('failed host lookup') ||
          text.contains('connection') ||
          text.contains('clientexception')) {
        return const Left(NetworkFailure());
      }
      return Left(UnexpectedFailure(error.toString()));
    }
  }
}
