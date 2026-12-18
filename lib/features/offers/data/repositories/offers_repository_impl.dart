import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/data/datasources/supabase_offers_data_source.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';

class OffersRepositoryImpl implements OffersRepository {
  OffersRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines.
  final SupabaseOffersDataSource? _dataSource;

  @override
  Future<Either<Failure, List<AdminPromoCode>>> getPromoCodes() =>
      _guard((dataSource) => dataSource.fetchPromoCodes());

  @override
  Future<Either<Failure, AdminPromoCode>> createPromoCode(
    PromoCodeDraft draft,
  ) => _guard((dataSource) => dataSource.createPromoCode(draft));

  @override
  Future<Either<Failure, AdminPromoCode>> updatePromoCode(
    String promoCodeId,
    PromoCodeDraft draft,
  ) => _guard((dataSource) => dataSource.updatePromoCode(promoCodeId, draft));

  @override
  Future<Either<Failure, void>> setPromoCodeActive(
    String promoCodeId,
    bool isActive,
  ) => _guard(
    (dataSource) => dataSource.setPromoCodeActive(promoCodeId, isActive),
  );

  @override
  Future<Either<Failure, void>> deletePromoCode(String promoCodeId) =>
      _guard((dataSource) => dataSource.deletePromoCode(promoCodeId));

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function(SupabaseOffersDataSource dataSource) run,
  ) async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await run(dataSource));
    } catch (error) {
      return Left(mapOffersFailure(error));
    }
  }
}

/// The RPC raises stable `matjary:<code>` messages and Postgres
/// reports constraint violations with stable SQLSTATE codes; map
/// both to typed failures so the UI shows localized text, never
/// raw SQL. Top-level so the mapping is unit-testable.
Failure mapOffersFailure(Object error) {
  final text = error.toString();
  if (text.contains('matjary:not_admin')) {
    return const NotAdminFailure();
  }
  if (text.contains('matjary:promo_has_orders')) {
    return const PromoHasOrdersFailure();
  }
  if (text.contains('matjary:promo_not_found')) {
    return const PromoNotFoundFailure();
  }
  if (text.contains('23505') ||
      text.contains('promo_codes_code_key') ||
      text.contains('duplicate key')) {
    return const DuplicatePromoCodeFailure();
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
