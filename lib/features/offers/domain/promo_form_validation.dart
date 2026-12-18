// Pure form validation for the promo-code editor, kept out of the
// widget so every rule is unit-tested. The database re-checks all
// of these (check constraints + the unique code); this layer
// exists so the admin gets a clear message before a round trip.

import 'package:matjary_admin/core/forms/amount_parsing.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';

enum PromoFormError {
  codeRequired,
  codeInvalid,
  discountValueInvalid,
  percentOutOfRange,
  fixedNotPositive,
  minOrderInvalid,
  minOrderNegative,
  maxDiscountInvalid,
  maxDiscountNotPositive,
  usageLimitInvalid,
  usageLimitNotPositive,
  expiresNotAfterStarts,
}

/// Codes are stored uppercase because the server matches them
/// case-insensitively (`upper(code) = upper(input)`) while the
/// unique constraint is case-sensitive: storing `welcome10` next
/// to `WELCOME10` would create two rows the matcher cannot tell
/// apart. Normalizing here makes the duplicate check honest.
String normalizePromoCode(String text) => text.trim().toUpperCase();

/// Letters/digits with inner dashes/underscores, 3-32 chars, no
/// spaces: what a customer can type without surprises.
final RegExp promoCodePattern = RegExp(r'^[A-Z0-9][A-Z0-9_-]{1,30}[A-Z0-9]$');

bool isValidPromoCodeFormat(String normalizedCode) =>
    promoCodePattern.hasMatch(normalizedCode);

class PromoFormValues {
  const PromoFormValues({
    required this.codeText,
    required this.discountType,
    required this.discountValueText,
    required this.minOrderText,
    required this.maxDiscountText,
    required this.usageLimitText,
    this.startsAt,
    this.expiresAt,
  });

  final String codeText;
  final DiscountType discountType;
  final String discountValueText;

  /// Empty means 0 (no minimum).
  final String minOrderText;

  /// Empty means no cap.
  final String maxDiscountText;

  /// Empty means unlimited.
  final String usageLimitText;
  final DateTime? startsAt;
  final DateTime? expiresAt;

  String get code => normalizePromoCode(codeText);
  double? get discountValue => parseAmountInput(discountValueText);
  double? get minOrderAmount =>
      minOrderText.trim().isEmpty ? 0 : parseAmountInput(minOrderText);
  double? get maxDiscountAmount =>
      maxDiscountText.trim().isEmpty ? null : parseAmountInput(maxDiscountText);
  int? get usageLimit =>
      usageLimitText.trim().isEmpty ? null : parseCountInput(usageLimitText);

  /// Only call when [validatePromoForm] returned no errors.
  PromoCodeDraft toDraft({required bool isActive}) {
    return PromoCodeDraft(
      code: code,
      discountType: discountType,
      discountValue: discountValue!,
      minOrderAmount: minOrderAmount!,
      maxDiscountAmount: maxDiscountAmount,
      startsAt: startsAt,
      expiresAt: expiresAt,
      usageLimit: usageLimit,
      isActive: isActive,
    );
  }
}

List<PromoFormError> validatePromoForm(PromoFormValues values) {
  final errors = <PromoFormError>[];

  if (values.code.isEmpty) {
    errors.add(PromoFormError.codeRequired);
  } else if (!isValidPromoCodeFormat(values.code)) {
    errors.add(PromoFormError.codeInvalid);
  }

  final discount = values.discountValue;
  if (discount == null) {
    errors.add(PromoFormError.discountValueInvalid);
  } else if (values.discountType == DiscountType.percent) {
    if (discount <= 0 || discount > 100) {
      errors.add(PromoFormError.percentOutOfRange);
    }
  } else if (discount <= 0) {
    errors.add(PromoFormError.fixedNotPositive);
  }

  final minOrder = values.minOrderAmount;
  if (minOrder == null) {
    errors.add(PromoFormError.minOrderInvalid);
  } else if (minOrder < 0) {
    errors.add(PromoFormError.minOrderNegative);
  }

  if (values.maxDiscountText.trim().isNotEmpty) {
    final maxDiscount = values.maxDiscountAmount;
    if (maxDiscount == null) {
      errors.add(PromoFormError.maxDiscountInvalid);
    } else if (maxDiscount <= 0) {
      errors.add(PromoFormError.maxDiscountNotPositive);
    }
  }

  if (values.usageLimitText.trim().isNotEmpty) {
    final usageLimit = values.usageLimit;
    if (usageLimit == null) {
      errors.add(PromoFormError.usageLimitInvalid);
    } else if (usageLimit <= 0) {
      errors.add(PromoFormError.usageLimitNotPositive);
    }
  }

  final startsAt = values.startsAt;
  final expiresAt = values.expiresAt;
  if (startsAt != null && expiresAt != null && !expiresAt.isAfter(startsAt)) {
    errors.add(PromoFormError.expiresNotAfterStarts);
  }

  return errors;
}
