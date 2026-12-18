import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';

class GetShippingRates {
  const GetShippingRates(this._repository);

  final ShippingRepository _repository;

  Future<Either<Failure, List<AdminShippingRate>>> call() =>
      _repository.getShippingRates();
}
