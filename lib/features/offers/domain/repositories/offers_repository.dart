import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';

abstract interface class OffersRepository {
  /// Every promo code (active and inactive), newest first. The
  /// list is small by nature, so search/filter run client-side.
  Future<Either<Failure, List<AdminPromoCode>>> getPromoCodes();

  Future<Either<Failure, AdminPromoCode>> createPromoCode(PromoCodeDraft draft);

  Future<Either<Failure, AdminPromoCode>> updatePromoCode(
    String promoCodeId,
    PromoCodeDraft draft,
  );

  Future<Either<Failure, void>> setPromoCodeActive(
    String promoCodeId,
    bool isActive,
  );

  /// Hard delete through the `admin_delete_promo_code` RPC.
  /// Refused with [PromoHasOrdersFailure] when the code was ever
  /// used; deactivate it instead.
  Future<Either<Failure, void>> deletePromoCode(String promoCodeId);
}
