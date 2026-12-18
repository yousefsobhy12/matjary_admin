// Pure form validation for the shipping-rate editor, kept out of
// the widget so every rule is unit-tested. The database re-checks
// all of these (check constraints); this layer exists so the
// admin gets a clear message before a round trip.

import 'package:matjary_admin/core/forms/amount_parsing.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';

enum ShippingFormError {
  feeInvalid,
  feeNegative,
  minDaysInvalid,
  minDaysNegative,
  maxDaysInvalid,
  maxDaysNegative,
  maxDaysBeforeMinDays,
}

class ShippingFormValues {
  const ShippingFormValues({
    required this.feeText,
    required this.minDaysText,
    required this.maxDaysText,
  });

  final String feeText;
  final String minDaysText;
  final String maxDaysText;

  double? get fee => parseAmountInput(feeText);
  int? get minDeliveryDays => parseCountInput(minDaysText);
  int? get maxDeliveryDays => parseCountInput(maxDaysText);

  /// Only call when [validateShippingForm] returned no errors.
  ShippingRateDraft toDraft({required bool isActive}) {
    return ShippingRateDraft(
      fee: fee!,
      minDeliveryDays: minDeliveryDays!,
      maxDeliveryDays: maxDeliveryDays!,
      isActive: isActive,
    );
  }
}

List<ShippingFormError> validateShippingForm(ShippingFormValues values) {
  final errors = <ShippingFormError>[];

  final fee = values.fee;
  if (fee == null) {
    errors.add(ShippingFormError.feeInvalid);
  } else if (fee < 0) {
    errors.add(ShippingFormError.feeNegative);
  }

  final minDays = values.minDeliveryDays;
  if (minDays == null) {
    errors.add(ShippingFormError.minDaysInvalid);
  } else if (minDays < 0) {
    errors.add(ShippingFormError.minDaysNegative);
  }

  final maxDays = values.maxDeliveryDays;
  if (maxDays == null) {
    errors.add(ShippingFormError.maxDaysInvalid);
  } else if (maxDays < 0) {
    errors.add(ShippingFormError.maxDaysNegative);
  }

  if (minDays != null &&
      maxDays != null &&
      minDays >= 0 &&
      maxDays >= 0 &&
      maxDays < minDays) {
    errors.add(ShippingFormError.maxDaysBeforeMinDays);
  }

  return errors;
}
