import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/data/datasources/supabase_shipping_data_source.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';

class ShippingRepositoryImpl implements ShippingRepository {
  ShippingRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines.
  final SupabaseShippingDataSource? _dataSource;

  @override
  Future<Either<Failure, List<AdminShippingRate>>> getShippingRates() =>
      _guard((dataSource) => dataSource.fetchShippingRates());

  @override
  Future<Either<Failure, AdminShippingRate>> updateShippingRate(
    String governorateCode,
    ShippingRateDraft draft,
  ) => _guard(
    (dataSource) => dataSource.updateShippingRate(governorateCode, draft),
  );

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function(SupabaseShippingDataSource dataSource) run,
  ) async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await run(dataSource));
    } catch (error) {
      return Left(mapShippingFailure(error));
    }
  }
}

/// Postgres reports constraint violations with stable SQLSTATE
/// codes; map them to typed failures so the UI shows localized
/// text, never raw SQL. Top-level so the mapping is unit-testable.
Failure mapShippingFailure(Object error) {
  final text = error.toString();
  if (text.contains('matjary:not_admin')) {
    return const NotAdminFailure();
  }
  if (text.contains('23514') || text.contains('violates check constraint')) {
    return const InvalidOfferDataFailure();
  }
  final lower = text.toLowerCase();
  if (lower.contains('socket') ||
      lower.contains('failed host lookup') ||
      lower.contains('connection') ||
      lower.contains('clientexception')) {
    return const NetworkFailure();
  }
  // Keep the detail: hiding it cost two diagnosis rounds in S4.
  return UnexpectedFailure(text);
}
