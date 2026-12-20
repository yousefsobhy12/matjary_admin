import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customer_details.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_state.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockCustomersRepository extends Mock implements CustomersRepository {}

AdminCustomer _customer(String id, String name) => AdminCustomer(
  id: id,
  name: name,
  phone: '0100000000$id',
  registeredAt: DateTime(2026, 12, 1),
  orderCount: 2,
  totalSpend: 750,
);

void main() {
  late _MockCustomersRepository repository;

  setUp(() => repository = _MockCustomersRepository());

  CustomersCubit buildCubit() =>
      CustomersCubit(getCustomers: GetCustomers(repository));

  blocTest<CustomersCubit, CustomersState>(
    'load emits loading then loaded with totals',
    build: () {
      when(() => repository.getCustomers()).thenAnswer(
        (_) async => Right([_customer('1', 'سارة'), _customer('2', 'عمر')]),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<CustomersState>().having(
        (s) => s.status,
        'status',
        CustomersStatus.loading,
      ),
      isA<CustomersState>()
          .having((s) => s.status, 'status', CustomersStatus.loaded)
          .having((s) => s.customers.length, 'customers', 2)
          .having((s) => s.totalOrders, 'totalOrders', 4)
          .having((s) => s.totalSpend, 'totalSpend', 1500),
    ],
  );

  blocTest<CustomersCubit, CustomersState>(
    'load failure emits failure state with the failure',
    build: () {
      when(() => repository.getCustomers())
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<CustomersState>(),
      isA<CustomersState>()
          .having((s) => s.status, 'status', CustomersStatus.failure)
          .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
    ],
  );

  blocTest<CustomersCubit, CustomersState>(
    'search applies after the debounce and needs two characters',
    build: () {
      when(() => repository.getCustomers()).thenAnswer(
        (_) async => Right([_customer('1', 'سارة'), _customer('2', 'عمر')]),
      );
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.load();
      cubit.setQuery('س');
      // One character: hint shows, nothing filters yet.
      expect(cubit.state.searchTooShort, isTrue);
      expect(cubit.state.visibleCustomers.length, 2);
      cubit.setQuery('سارة');
      expect(cubit.state.appliedQuery, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(cubit.state.visibleCustomers.single.name, 'سارة');
      cubit.setQuery('');
      expect(cubit.state.appliedQuery, isEmpty);
      expect(cubit.state.visibleCustomers.length, 2);
    },
  );

  blocTest<CustomerDetailsCubit, CustomerDetailsState>(
    'details load emits loaded with addresses and orders',
    build: () {
      when(() => repository.getCustomerDetails('1')).thenAnswer(
        (_) async => Right(
          AdminCustomerDetails(
            customer: _customer('1', 'سارة'),
            addresses: const [],
            orders: const [],
          ),
        ),
      );
      return CustomerDetailsCubit(
        customerId: '1',
        getCustomerDetails: GetCustomerDetails(repository),
      );
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<CustomerDetailsState>(),
      isA<CustomerDetailsState>()
          .having((s) => s.status, 'status', CustomerDetailsStatus.loaded)
          .having((s) => s.details?.customer.name, 'name', 'سارة'),
    ],
  );

  blocTest<CustomerDetailsCubit, CustomerDetailsState>(
    'unknown customer emits the not-found failure',
    build: () {
      when(() => repository.getCustomerDetails('nope'))
          .thenAnswer((_) async => const Left(CustomerNotFoundFailure()));
      return CustomerDetailsCubit(
        customerId: 'nope',
        getCustomerDetails: GetCustomerDetails(repository),
      );
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<CustomerDetailsState>(),
      isA<CustomerDetailsState>()
          .having((s) => s.status, 'status', CustomerDetailsStatus.failure)
          .having((s) => s.failure, 'failure', isA<CustomerNotFoundFailure>()),
    ],
  );
}
