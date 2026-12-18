import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/data/models/promo_code_models.dart';
import 'package:matjary_admin/features/offers/data/repositories/offers_repository_impl.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/promo_form_validation.dart';

AdminPromoCode _code({
  bool isActive = true,
  DateTime? startsAt,
  DateTime? expiresAt,
  int? usageLimit,
  int usedCount = 0,
}) {
  return AdminPromoCode(
    id: 'p1',
    code: 'WELCOME10',
    discountType: DiscountType.percent,
    discountValue: 10,
    minOrderAmount: 500,
    maxDiscountAmount: 200,
    startsAt: startsAt,
    expiresAt: expiresAt,
    usageLimit: usageLimit,
    usedCount: usedCount,
    isActive: isActive,
  );
}

PromoFormValues _values({
  String codeText = 'WELCOME10',
  DiscountType discountType = DiscountType.percent,
  String discountValueText = '10',
  String minOrderText = '',
  String maxDiscountText = '',
  String usageLimitText = '',
  DateTime? startsAt,
  DateTime? expiresAt,
}) {
  return PromoFormValues(
    codeText: codeText,
    discountType: discountType,
    discountValueText: discountValueText,
    minOrderText: minOrderText,
    maxDiscountText: maxDiscountText,
    usageLimitText: usageLimitText,
    startsAt: startsAt,
    expiresAt: expiresAt,
  );
}

void main() {
  group('promo status derivation', () {
    final now = DateTime(2026, 12, 19, 12);

    test('active code with no window is active', () {
      expect(_code().statusAt(now), PromoCodeStatus.active);
    });

    test('inactive wins over every other state', () {
      final code = _code(
        isActive: false,
        expiresAt: now.subtract(const Duration(days: 1)),
      );
      expect(code.statusAt(now), PromoCodeStatus.inactive);
    });

    test('future start is not started yet', () {
      final code = _code(startsAt: now.add(const Duration(days: 1)));
      expect(code.statusAt(now), PromoCodeStatus.notStarted);
    });

    test('expiry at or before now is expired, like the RPC', () {
      expect(_code(expiresAt: now).statusAt(now), PromoCodeStatus.expired);
      final code = _code(expiresAt: now.add(const Duration(minutes: 1)));
      expect(code.statusAt(now), PromoCodeStatus.active);
    });

    test('reaching the usage limit is exhausted', () {
      final code = _code(usageLimit: 3, usedCount: 3);
      expect(code.statusAt(now), PromoCodeStatus.exhausted);
      final under = _code(usageLimit: 3, usedCount: 2);
      expect(under.statusAt(now), PromoCodeStatus.active);
    });
  });

  group('code normalization and format', () {
    test('codes are stored uppercase without surrounding spaces', () {
      expect(normalizePromoCode('  welcome10 '), 'WELCOME10');
    });

    test('format accepts letters, digits, dashes, underscores', () {
      expect(isValidPromoCodeFormat('WELCOME10'), isTrue);
      expect(isValidPromoCodeFormat('EID-2026_X'), isTrue);
    });

    test('format rejects spaces, short codes and edge symbols', () {
      expect(isValidPromoCodeFormat('WEL COME'), isFalse);
      expect(isValidPromoCodeFormat('AB'), isFalse);
      expect(isValidPromoCodeFormat('-WELCOME'), isFalse);
      expect(isValidPromoCodeFormat('WELCOME-'), isFalse);
      expect(isValidPromoCodeFormat('خصم10'), isFalse);
    });
  });

  group('promo form validation', () {
    test('a plain percent code is valid, empty optionals mean none', () {
      final values = _values();
      expect(validatePromoForm(values), isEmpty);
      final draft = values.toDraft(isActive: true);
      expect(draft.code, 'WELCOME10');
      expect(draft.minOrderAmount, 0);
      expect(draft.maxDiscountAmount, isNull);
      expect(draft.usageLimit, isNull);
    });

    test('lowercase input normalizes before validation', () {
      expect(validatePromoForm(_values(codeText: 'welcome10')), isEmpty);
    });

    test('percent must be 1-100', () {
      expect(
        validatePromoForm(_values(discountValueText: '0')),
        contains(PromoFormError.percentOutOfRange),
      );
      expect(
        validatePromoForm(_values(discountValueText: '101')),
        contains(PromoFormError.percentOutOfRange),
      );
      expect(validatePromoForm(_values(discountValueText: '100')), isEmpty);
    });

    test('fixed discount must be positive', () {
      expect(
        validatePromoForm(
          _values(discountType: DiscountType.fixed, discountValueText: '0'),
        ),
        contains(PromoFormError.fixedNotPositive),
      );
      expect(
        validatePromoForm(
          _values(discountType: DiscountType.fixed, discountValueText: '100'),
        ),
        isEmpty,
      );
    });

    test('limits are checked when present', () {
      expect(
        validatePromoForm(_values(minOrderText: '-5')),
        contains(PromoFormError.minOrderNegative),
      );
      expect(
        validatePromoForm(_values(maxDiscountText: '0')),
        contains(PromoFormError.maxDiscountNotPositive),
      );
      expect(
        validatePromoForm(_values(usageLimitText: '0')),
        contains(PromoFormError.usageLimitNotPositive),
      );
      expect(
        validatePromoForm(_values(usageLimitText: '2.5')),
        contains(PromoFormError.usageLimitInvalid),
      );
    });

    test('Arabic-Indic digits are accepted', () {
      final values = _values(
        discountValueText: '١٠',
        minOrderText: '٥٠٠',
        usageLimitText: '٣',
      );
      expect(validatePromoForm(values), isEmpty);
      expect(values.discountValue, 10);
      expect(values.usageLimit, 3);
    });

    test('expiry must be after start', () {
      final start = DateTime(2026, 12, 20);
      expect(
        validatePromoForm(_values(startsAt: start, expiresAt: start)),
        contains(PromoFormError.expiresNotAfterStarts),
      );
      expect(
        validatePromoForm(
          _values(
            startsAt: start,
            expiresAt: start.add(const Duration(days: 1)),
          ),
        ),
        isEmpty,
      );
    });
  });

  group('promo models', () {
    test('row parsing handles numeric strings and dates', () {
      final code = promoCodeFromMap({
        'id': 'p1',
        'code': 'SAVE100',
        'discount_type': 'fixed',
        'discount_value': '100.00',
        'min_order_amount': 1000,
        'max_discount_amount': null,
        'starts_at': '2026-01-01T00:00:00+00:00',
        'expires_at': null,
        'usage_limit': null,
        'used_count': 3,
        'is_active': true,
      });
      expect(code.discountType, DiscountType.fixed);
      expect(code.discountValue, 100);
      expect(code.minOrderAmount, 1000);
      expect(code.maxDiscountAmount, isNull);
      expect(code.startsAt, isNotNull);
      expect(code.usedCount, 3);
    });

    test('draft map never sends used_count or timestamps', () {
      final map = promoDraftToMap(
        const PromoCodeDraft(
          code: 'NEW10',
          discountType: DiscountType.percent,
          discountValue: 10,
          minOrderAmount: 0,
          isActive: true,
        ),
      );
      expect(map.keys, isNot(contains('used_count')));
      expect(map.keys, isNot(contains('created_at')));
      expect(map.keys, isNot(contains('updated_at')));
      expect(map['discount_type'], 'percent');
    });
  });

  group('offers failure mapping', () {
    test('RPC codes map to typed failures', () {
      expect(
        mapOffersFailure(Exception('matjary:promo_has_orders')),
        isA<PromoHasOrdersFailure>(),
      );
      expect(
        mapOffersFailure(Exception('matjary:promo_not_found')),
        isA<PromoNotFoundFailure>(),
      );
      expect(
        mapOffersFailure(Exception('matjary:not_admin')),
        isA<NotAdminFailure>(),
      );
    });

    test('unique violation is a duplicate code, check is invalid data', () {
      expect(
        mapOffersFailure(Exception('23505 duplicate key promo_codes_code_key')),
        isA<DuplicatePromoCodeFailure>(),
      );
      expect(
        mapOffersFailure(Exception('23514 violates check constraint')),
        isA<InvalidOfferDataFailure>(),
      );
    });

    test('unexpected failures keep their detail', () {
      final failure = mapOffersFailure(Exception('boom detail'));
      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure).message, contains('boom'));
    });
  });
}
