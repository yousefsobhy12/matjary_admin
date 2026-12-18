import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/data/models/shipping_rate_models.dart';
import 'package:matjary_admin/features/shipping/data/repositories/shipping_repository_impl.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/shipping_form_validation.dart';

const _cairo = AdminShippingRate(
  governorateCode: 'cairo',
  nameAr: 'القاهرة',
  nameEn: 'Cairo',
  fee: 50,
  minDeliveryDays: 1,
  maxDeliveryDays: 2,
  isActive: true,
);

void main() {
  group('shipping search', () {
    test('matches Arabic name, English name and code', () {
      expect(_cairo.matchesQuery('القاهرة'), isTrue);
      expect(_cairo.matchesQuery('cai'), isTrue);
      expect(_cairo.matchesQuery('CAIRO'), isTrue);
      expect(_cairo.matchesQuery('giza'), isFalse);
      expect(_cairo.matchesQuery(''), isTrue);
    });
  });

  group('shipping form validation', () {
    ShippingFormValues values({
      String feeText = '50',
      String minDaysText = '1',
      String maxDaysText = '2',
    }) => ShippingFormValues(
      feeText: feeText,
      minDaysText: minDaysText,
      maxDaysText: maxDaysText,
    );

    test('a normal rate is valid, zero fee is allowed', () {
      expect(validateShippingForm(values()), isEmpty);
      expect(validateShippingForm(values(feeText: '0')), isEmpty);
    });

    test('negative fee and days are rejected', () {
      expect(
        validateShippingForm(values(feeText: '-1')),
        contains(ShippingFormError.feeNegative),
      );
      expect(
        validateShippingForm(values(minDaysText: '-1')),
        contains(ShippingFormError.minDaysNegative),
      );
      expect(
        validateShippingForm(values(maxDaysText: '-1')),
        contains(ShippingFormError.maxDaysNegative),
      );
    });

    test('max days cannot be before min days', () {
      expect(
        validateShippingForm(values(minDaysText: '3', maxDaysText: '2')),
        contains(ShippingFormError.maxDaysBeforeMinDays),
      );
      expect(
        validateShippingForm(values(minDaysText: '2', maxDaysText: '2')),
        isEmpty,
      );
    });

    test('Arabic-Indic digits are accepted', () {
      final form = values(feeText: '٧٥', minDaysText: '٢', maxDaysText: '٤');
      expect(validateShippingForm(form), isEmpty);
      expect(form.fee, 75);
      expect(form.minDeliveryDays, 2);
    });
  });

  group('shipping models', () {
    test('row parsing handles numeric strings', () {
      final rate = shippingRateFromMap({
        'governorate_code': 'cairo',
        'name_ar': 'القاهرة',
        'name_en': 'Cairo',
        'fee': '50.00',
        'min_delivery_days': 1,
        'max_delivery_days': 2,
        'is_active': true,
      });
      expect(rate, _cairo);
    });

    test('draft map only sends the writable columns', () {
      final map = shippingDraftToMap(
        const ShippingRateDraft(
          fee: 60,
          minDeliveryDays: 1,
          maxDeliveryDays: 3,
          isActive: false,
        ),
      );
      expect(map.keys.toSet(), {
        'fee',
        'min_delivery_days',
        'max_delivery_days',
        'is_active',
      });
    });
  });

  group('shipping failure mapping', () {
    test('check violation is invalid data, detail is kept otherwise', () {
      expect(
        mapShippingFailure(Exception('23514 violates check constraint')),
        isA<InvalidOfferDataFailure>(),
      );
      final failure = mapShippingFailure(Exception('boom detail'));
      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure).message, contains('boom'));
    });
  });
}
