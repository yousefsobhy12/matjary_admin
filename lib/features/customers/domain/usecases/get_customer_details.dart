import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';

class GetCustomerDetails {
  const GetCustomerDetails(this._repository);

  final CustomersRepository _repository;

  Future<Either<Failure, AdminCustomerDetails>> call(String customerId) =>
      _repository.getCustomerDetails(customerId);
}
