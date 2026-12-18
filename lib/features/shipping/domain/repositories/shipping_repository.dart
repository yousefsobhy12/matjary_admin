import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';

abstract interface class ShippingRepository {
  /// Every governorate rate (active and inactive), cheapest
  /// first. Search runs client-side over the fixed 27 rows.
  Future<Either<Failure, List<AdminShippingRate>>> getShippingRates();

  Future<Either<Failure, AdminShippingRate>> updateShippingRate(
    String governorateCode,
    ShippingRateDraft draft,
  );
}
