import 'package:equatable/equatable.dart';

/// Typed failures returned by repositories as `Left` values (fpdart
/// `Either`), so the UI maps kinds to localized messages instead of
/// parsing exception text.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => [];
}

/// Email/password rejected by Supabase Auth.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure();
}

/// The request never reached the server (offline, DNS, timeout).
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Started without the Supabase dart-defines.
final class NotConfiguredFailure extends Failure {
  const NotConfiguredFailure();
}

/// The signed-in account is not an admin (`matjary:not_admin`).
final class NotAdminFailure extends Failure {
  const NotAdminFailure();
}

/// The order cannot move to the requested status from its current
/// one (`matjary:invalid_order_transition`).
final class InvalidOrderTransitionFailure extends Failure {
  const InvalidOrderTransitionFailure();
}

/// Confirming an online order that has not been paid yet
/// (`matjary:order_not_paid`); confirmation comes from the payment
/// webhook, not the dashboard.
final class OrderNotPaidFailure extends Failure {
  const OrderNotPaidFailure();
}

/// No such order (`matjary:order_not_found`).
final class OrderNotFoundFailure extends Failure {
  const OrderNotFoundFailure();
}

/// Anything else; [message] is for logs, never shown raw to the user.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([this.message]);

  final String? message;

  @override
  List<Object?> get props => [message];
}

/// No such customer, or the id belongs to an admin account
/// (`matjary:customer_not_found`); admins are not listed as
/// customers.
final class CustomerNotFoundFailure extends Failure {
  const CustomerNotFoundFailure();
}

/// No such product (`matjary:product_not_found`).
final class ProductNotFoundFailure extends Failure {
  const ProductNotFoundFailure();
}

/// The product has orders, so hard delete is refused
/// (`matjary:product_has_orders`); deactivate it instead.
final class ProductHasOrdersFailure extends Failure {
  const ProductHasOrdersFailure();
}

/// A unique value already exists (product slug or variant SKU).
final class DuplicateValueFailure extends Failure {
  const DuplicateValueFailure();
}

/// The database rejected the values (check constraint), e.g. a
/// compare-at price that is not above the price.
final class InvalidProductDataFailure extends Failure {
  const InvalidProductDataFailure();
}

/// No such promo code (`matjary:promo_not_found`).
final class PromoNotFoundFailure extends Failure {
  const PromoNotFoundFailure();
}

/// The promo code was used in orders, so hard delete is refused
/// (`matjary:promo_has_orders`); deactivate it instead.
final class PromoHasOrdersFailure extends Failure {
  const PromoHasOrdersFailure();
}

/// A promo code with the same text already exists. Matching is
/// case-insensitive on the server, so `welcome10` collides with
/// `WELCOME10`.
final class DuplicatePromoCodeFailure extends Failure {
  const DuplicatePromoCodeFailure();
}

/// The database rejected the values (check constraint) in an
/// offers/shipping write, e.g. a percent discount above 100 or a
/// delivery window whose max is below its min.
final class InvalidOfferDataFailure extends Failure {
  const InvalidOfferDataFailure();
}

/// The storage API rejected an image upload/remove. [detail] is
/// the server's own status + message (never a token), shown in
/// the UI so a failure screenshot is diagnosable as-is.
final class ImageStorageFailure extends Failure {
  const ImageStorageFailure([this.detail]);

  final String? detail;

  @override
  List<Object?> get props => [detail];
}

/// Image upload/delete attempted in the guest demo, where storage
/// must never be called; the UI explains instead of failing raw.
final class DemoImageUploadFailure extends Failure {
  const DemoImageUploadFailure();
}
