import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/data/models/customer_models.dart';
import 'package:matjary_admin/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';

AdminCustomer _customer({
  String id = 'c1',
  String? name = 'سارة أحمد',
  String? phone = '01001234567',
}) {
  return AdminCustomer(
    id: id,
    name: name,
    phone: phone,
    registeredAt: DateTime(2026, 12, 1),
    orderCount: 0,
    totalSpend: 0,
  );
}

CustomerOrderRecord _order({
  String userId = 'c1',
  OrderStatus status = OrderStatus.delivered,
  double total = 500,
  DateTime? placedAt,
}) {
  return CustomerOrderRecord(
    userId: userId,
    status: status,
    total: total,
    placedAt: placedAt ?? DateTime(2026, 12, 10),
  );
}

void main() {
  group('aggregateCustomers', () {
    test('counts every order but excludes cancelled from spend', () {
      final result = aggregateCustomers(
        [_customer(), _customer(id: 'c2', name: 'عمر خالد')],
        [
          _order(total: 500, placedAt: DateTime(2026, 12, 10)),
          _order(
            status: OrderStatus.cancelled,
            total: 900,
            placedAt: DateTime(2026, 12, 12),
          ),
          _order(total: 250.5, placedAt: DateTime(2026, 12, 11)),
          _order(userId: 'someone-else', total: 9999),
        ],
      );

      expect(result[0].orderCount, 3);
      expect(result[0].totalSpend, 750.5);
      // Last order is the cancelled one: it was still placed.
      expect(result[0].lastOrderAt, DateTime(2026, 12, 12));
      expect(result[1].orderCount, 0);
      expect(result[1].totalSpend, 0);
      expect(result[1].lastOrderAt, isNull);
    });
  });

  group('filterCustomers', () {
    final customers = [
      _customer(),
      _customer(id: 'c2', name: 'Omar Khaled', phone: '01119876543'),
      _customer(id: 'c3', name: null, phone: null),
    ];

    test('empty query returns everyone', () {
      expect(filterCustomers(customers, '  '), customers);
    });

    test('matches Arabic name variants like product search', () {
      // ساره with ه finds سارة with ة.
      expect(filterCustomers(customers, 'ساره').single.id, 'c1');
      expect(filterCustomers(customers, 'احمد').single.id, 'c1');
    });

    test('matches Latin name case-insensitively', () {
      expect(filterCustomers(customers, 'omar').single.id, 'c2');
    });

    test('matches phone digits, Arabic-Indic included', () {
      expect(filterCustomers(customers, '0100123').single.id, 'c1');
      expect(filterCustomers(customers, '٠١١١٩٨٧').single.id, 'c2');
    });

    test('no match returns empty', () {
      expect(filterCustomers(customers, 'zzz'), isEmpty);
    });
  });

  group('customer models', () {
    test('profile row parses, blank name/phone become null', () {
      final customer = customerFromMap({
        'id': 'c1',
        'full_name': '  ',
        'phone': null,
        'avatar_url': '',
        'created_at': '2026-12-01T10:00:00Z',
      });
      expect(customer.name, isNull);
      expect(customer.phone, isNull);
      expect(customer.avatarUrl, isNull);
      expect(customer.registeredAt.isUtc, isFalse);
    });

    test('address row resolves governorate names, falls back to code', () {
      final row = {
        'id': 'a1',
        'label': 'المنزل',
        'recipient_name': 'سارة أحمد',
        'phone': '01001234567',
        'governorate_code': 'cairo',
        'city': 'مدينة نصر',
        'street': 'شارع مصطفى النحاس',
        'building': '12',
        'floor': null,
        'apartment': '5',
        'notes': null,
        'is_default': true,
      };
      final withNames = customerAddressFromMap(
        row,
        governorates: const {'cairo': (ar: 'القاهرة', en: 'Cairo')},
      );
      expect(withNames.governorateFor('ar'), 'القاهرة');
      expect(withNames.governorateFor('en'), 'Cairo');
      expect(customerAddressFromMap(row).governorateFor('ar'), 'cairo');
    });
  });

  group('mapCustomersFailure', () {
    test('maps the not-found and not-admin codes', () {
      expect(
        mapCustomersFailure(Exception('matjary:customer_not_found')),
        isA<CustomerNotFoundFailure>(),
      );
      expect(
        mapCustomersFailure(Exception('matjary:not_admin')),
        isA<NotAdminFailure>(),
      );
    });

    test('maps network errors and keeps unexpected detail', () {
      expect(
        mapCustomersFailure(Exception('SocketException: failed')),
        isA<NetworkFailure>(),
      );
      final failure = mapCustomersFailure(Exception('boom detail'));
      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure).message, contains('boom detail'));
    });
  });
}
