import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';

class GetCustomers {
  const GetCustomers(this._repository);

  final CustomersRepository _repository;

  Future<Either<Failure, List<AdminCustomer>>> call() =>
      _repository.getCustomers();
}
