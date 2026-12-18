import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';

class GetPromoCodes {
  const GetPromoCodes(this._repository);

  final OffersRepository _repository;

  Future<Either<Failure, List<AdminPromoCode>>> call() =>
      _repository.getPromoCodes();
}
