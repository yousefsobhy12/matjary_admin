import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/data/datasources/supabase_customers_data_source.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';

class CustomersRepositoryImpl implements CustomersRepository {
  CustomersRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines.
  final SupabaseCustomersDataSource? _dataSource;

  @override
  Future<Either<Failure, List<AdminCustomer>>> getCustomers() =>
      _guard((dataSource) => dataSource.fetchCustomers());

  @override
  Future<Either<Failure, AdminCustomerDetails>> getCustomerDetails(
    String customerId,
  ) => _guard((dataSource) => dataSource.fetchCustomerDetails(customerId));

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function(SupabaseCustomersDataSource dataSource) run,
  ) async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await run(dataSource));
    } catch (error) {
      return Left(mapCustomersFailure(error));
    }
  }
}

/// Maps server errors to typed failures so the UI shows localized
/// text. Top-level so the mapping is unit-testable.
Failure mapCustomersFailure(Object error) {
  final text = error.toString();
  if (text.contains('matjary:customer_not_found')) {
    return const CustomerNotFoundFailure();
  }
  if (text.contains('matjary:not_admin')) {
    return const NotAdminFailure();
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
