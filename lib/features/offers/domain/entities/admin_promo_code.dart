import 'package:equatable/equatable.dart';

/// How a promo code discounts an order, mirroring the
/// `discount_type` enum and the math in `validate_promo_code` /
/// `place_order`: percent of the subtotal, or a fixed amount.
enum DiscountType {
  percent('percent'),
  fixed('fixed');

  const DiscountType(this.dbValue);

  final String dbValue;

  static DiscountType fromDb(String? value) =>
      value == 'fixed' ? DiscountType.fixed : DiscountType.percent;
}

/// What a code's state means for a customer right now, derived
/// from the same rules `validate_promo_code` enforces. The list
/// badge shows this instead of a bare active/inactive flag, so an
/// expired or exhausted code never looks usable.
enum PromoCodeStatus { active, inactive, notStarted, expired, exhausted }

/// List filter by the stored active flag (the chips), independent
/// of the derived [PromoCodeStatus] badge.
enum PromoStatusFilter { all, active, inactive }

/// One promo code as the dashboard reads it. [usedCount] is
/// server-owned (place_order increments, cancel/abandon
/// decrement) and read-only here: the client has no grant to
/// write it.
class AdminPromoCode extends Equatable {
  const AdminPromoCode({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    required this.usedCount,
    required this.isActive,
    this.maxDiscountAmount,
    this.startsAt,
    this.expiresAt,
    this.usageLimit,
  });

  final String id;

  /// Stored uppercase; matching on the server is case-insensitive.
  final String code;
  final DiscountType discountType;

  /// Percent (1-100) or fixed EGP amount, per [discountType].
  final double discountValue;

  /// Minimum subtotal for the code to apply; 0 means no minimum.
  final double minOrderAmount;

  /// Cap on the computed discount; null means uncapped (still
  /// never above the subtotal).
  final double? maxDiscountAmount;
  final DateTime? startsAt;
  final DateTime? expiresAt;

  /// Total uses allowed; null means unlimited.
  final int? usageLimit;
  final int usedCount;
  final bool isActive;

  bool get hasBeenUsed => usedCount > 0;

  PromoCodeStatus statusAt(DateTime now) {
    if (!isActive) return PromoCodeStatus.inactive;
    if (startsAt != null && startsAt!.isAfter(now)) {
      return PromoCodeStatus.notStarted;
    }
    if (expiresAt != null && !expiresAt!.isAfter(now)) {
      return PromoCodeStatus.expired;
    }
    if (usageLimit != null && usedCount >= usageLimit!) {
      return PromoCodeStatus.exhausted;
    }
    return PromoCodeStatus.active;
  }

  AdminPromoCode copyWith({bool? isActive}) {
    return AdminPromoCode(
      id: id,
      code: code,
      discountType: discountType,
      discountValue: discountValue,
      minOrderAmount: minOrderAmount,
      maxDiscountAmount: maxDiscountAmount,
      startsAt: startsAt,
      expiresAt: expiresAt,
      usageLimit: usageLimit,
      usedCount: usedCount,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    discountType,
    discountValue,
    minOrderAmount,
    maxDiscountAmount,
    startsAt,
    expiresAt,
    usageLimit,
    usedCount,
    isActive,
  ];
}

/// The editable fields of a promo code (everything except the id
/// and the server-owned used_count).
class PromoCodeDraft extends Equatable {
  const PromoCodeDraft({
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    required this.isActive,
    this.maxDiscountAmount,
    this.startsAt,
    this.expiresAt,
    this.usageLimit,
  });

  /// Already normalized to uppercase by the form layer.
  final String code;
  final DiscountType discountType;
  final double discountValue;
  final double minOrderAmount;
  final double? maxDiscountAmount;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final int? usageLimit;
  final bool isActive;

  @override
  List<Object?> get props => [
    code,
    discountType,
    discountValue,
    minOrderAmount,
    maxDiscountAmount,
    startsAt,
    expiresAt,
    usageLimit,
    isActive,
  ];
}
