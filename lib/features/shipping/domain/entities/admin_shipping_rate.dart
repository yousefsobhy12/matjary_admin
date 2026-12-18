import 'package:equatable/equatable.dart';

/// One governorate's shipping rate as the dashboard reads it. The
/// 27 governorates are fixed (no insert/delete path) and their
/// names/codes are not editable; fee, delivery window and the
/// active flag are. Deactivating a governorate means customers
/// cannot order to it (`shipping_unavailable` in place_order).
class AdminShippingRate extends Equatable {
  const AdminShippingRate({
    required this.governorateCode,
    required this.nameAr,
    required this.nameEn,
    required this.fee,
    required this.minDeliveryDays,
    required this.maxDeliveryDays,
    required this.isActive,
  });

  final String governorateCode;
  final String nameAr;
  final String nameEn;

  /// Shipping fee in EGP, snapshotted onto each order at
  /// checkout, so changing it only affects new orders.
  final double fee;
  final int minDeliveryDays;
  final int maxDeliveryDays;
  final bool isActive;

  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// Search matches either language's name or the code, so the
  /// admin finds a governorate whichever language the UI is in.
  bool matchesQuery(String query) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return true;
    return nameAr.contains(query.trim()) ||
        nameEn.toLowerCase().contains(term) ||
        governorateCode.contains(term);
  }

  AdminShippingRate copyWith({
    double? fee,
    int? minDeliveryDays,
    int? maxDeliveryDays,
    bool? isActive,
  }) {
    return AdminShippingRate(
      governorateCode: governorateCode,
      nameAr: nameAr,
      nameEn: nameEn,
      fee: fee ?? this.fee,
      minDeliveryDays: minDeliveryDays ?? this.minDeliveryDays,
      maxDeliveryDays: maxDeliveryDays ?? this.maxDeliveryDays,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    governorateCode,
    nameAr,
    nameEn,
    fee,
    minDeliveryDays,
    maxDeliveryDays,
    isActive,
  ];
}

/// The editable fields of a shipping rate.
class ShippingRateDraft extends Equatable {
  const ShippingRateDraft({
    required this.fee,
    required this.minDeliveryDays,
    required this.maxDeliveryDays,
    required this.isActive,
  });

  final double fee;
  final int minDeliveryDays;
  final int maxDeliveryDays;
  final bool isActive;

  @override
  List<Object?> get props => [fee, minDeliveryDays, maxDeliveryDays, isActive];
}
