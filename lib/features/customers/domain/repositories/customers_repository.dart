import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';

/// Read-only by design: the dashboard never writes customer data.
/// Reads ride the S1 admin read policies on profiles / addresses /
/// orders, so a regular customer account sees none of this.
abstract interface class CustomersRepository {
  /// Every non-admin profile, newest registered first, with order
  /// count and total spend folded in.
  Future<Either<Failure, List<AdminCustomer>>> getCustomers();

  /// One customer with their addresses and orders. Fails with
  /// [CustomerNotFoundFailure] when the id is unknown or belongs to
  /// an admin account.
  Future<Either<Failure, AdminCustomerDetails>> getCustomerDetails(
    String customerId,
  );
}
