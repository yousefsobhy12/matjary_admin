import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';

/// Localized message for a shipping failure; raw SQL never
/// reaches the UI, but unexpected failures keep their detail
/// (truncated) so a screenshot is diagnosable as-is -- hiding it
/// cost two diagnosis rounds in S4.
String shippingFailureMessage(AppLocalizations l10n, Failure? failure) {
  return switch (failure) {
    NetworkFailure() => l10n.networkError,
    NotConfiguredFailure() => l10n.notConfiguredError,
    NotAdminFailure() => l10n.notAdminError,
    InvalidOfferDataFailure() => l10n.invalidShippingDataError,
    UnexpectedFailure(:final message) =>
      message == null || message.isEmpty
          ? l10n.genericError
          : l10n.unexpectedErrorDetail(
              message.length > 220 ? '${message.substring(0, 220)}…' : message,
            ),
    _ => l10n.genericError,
  };
}

/// "1-2 days", or a single number when the window is one value.
String deliveryWindowLabel(AppLocalizations l10n, AdminShippingRate rate) {
  if (rate.minDeliveryDays == rate.maxDeliveryDays) {
    return l10n.deliveryWindowSameDay(rate.minDeliveryDays);
  }
  return l10n.deliveryWindow(rate.minDeliveryDays, rate.maxDeliveryDays);
}
