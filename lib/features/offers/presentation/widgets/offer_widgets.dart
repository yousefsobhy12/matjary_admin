import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';

/// Localized message for an offers failure; raw SQL never reaches
/// the UI, but unexpected failures keep their detail (truncated)
/// so a screenshot is diagnosable as-is -- hiding it cost two
/// diagnosis rounds in S4.
String offersFailureMessage(AppLocalizations l10n, Failure? failure) {
  return switch (failure) {
    NetworkFailure() => l10n.networkError,
    NotConfiguredFailure() => l10n.notConfiguredError,
    NotAdminFailure() => l10n.notAdminError,
    PromoHasOrdersFailure() => l10n.promoHasOrdersError,
    PromoNotFoundFailure() => l10n.promoNotFoundError,
    DuplicatePromoCodeFailure() => l10n.duplicatePromoCodeError,
    InvalidOfferDataFailure() => l10n.invalidOfferDataError,
    UnexpectedFailure(:final message) =>
      message == null || message.isEmpty
          ? l10n.genericError
          : l10n.unexpectedErrorDetail(
              message.length > 220 ? '${message.substring(0, 220)}…' : message,
            ),
    _ => l10n.genericError,
  };
}

String promoStatusLabel(AppLocalizations l10n, PromoCodeStatus status) {
  return switch (status) {
    PromoCodeStatus.active => l10n.promoStatusActive,
    PromoCodeStatus.inactive => l10n.promoStatusInactive,
    PromoCodeStatus.notStarted => l10n.promoStatusNotStarted,
    PromoCodeStatus.expired => l10n.promoStatusExpired,
    PromoCodeStatus.exhausted => l10n.promoStatusExhausted,
  };
}

/// "10% off" / "100 EGP off", trimming a trailing .0 on percents.
String promoDiscountLabel(BuildContext context, AdminPromoCode code) {
  final l10n = AppLocalizations.of(context);
  return switch (code.discountType) {
    DiscountType.percent => l10n.promoPercentValue(
      code.discountValue == code.discountValue.roundToDouble()
          ? '${code.discountValue.toInt()}'
          : '${code.discountValue}',
    ),
    DiscountType.fixed => l10n.promoFixedValue(
      formatMoney(context, code.discountValue),
    ),
  };
}

String formatPromoDate(BuildContext context, DateTime dateTime) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(dateTime);
}
