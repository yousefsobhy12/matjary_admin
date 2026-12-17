// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actionCancelOrder => 'Cancel order';

  @override
  String get actionConfirmOrder => 'Confirm order';

  @override
  String get actionMarkDelivered => 'Mark delivered';

  @override
  String get actionShipOrder => 'Ship order';

  @override
  String get actionStartPreparing => 'Start preparing';

  @override
  String get addressNotes => 'Address notes';

  @override
  String get adminAccount => 'Admin account';

  @override
  String get allStatuses => 'All';

  @override
  String get apartment => 'Apartment';

  @override
  String get appTitle => 'Matjary Admin';

  @override
  String get arabic => 'Arabic';

  @override
  String get awaitingPaymentNote =>
      'This online order has not been paid yet, so it cannot be confirmed from here. Confirmation arrives automatically once payment succeeds.';

  @override
  String get backToOrders => 'Back to orders';

  @override
  String get building => 'Building';

  @override
  String get cancelOrderBody =>
      'Stock goes back and the customer sees the order as cancelled. This cannot be undone.';

  @override
  String get cancelOrderTitle => 'Cancel this order?';

  @override
  String get city => 'City';

  @override
  String get comingSoonBody =>
      'This section is under construction and will light up in a later session.';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get confirmCancelOrder => 'Yes, cancel it';

  @override
  String get courier => 'Courier';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get customer => 'Customer';

  @override
  String get customerAndAddress => 'Customer and address';

  @override
  String get customers => 'Customers';

  @override
  String get darkMode => 'Dark';

  @override
  String get deliveryTracking => 'Delivery tracking';

  @override
  String get discount => 'Discount';

  @override
  String get email => 'Email';

  @override
  String get english => 'English';

  @override
  String get estimatedDelivery => 'Estimated delivery';

  @override
  String get floor => 'Floor';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get governorate => 'Governorate';

  @override
  String get invalidCredentials => 'Email or password is incorrect.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidTransitionError =>
      'The order cannot move to that status from where it is now. The page was refreshed.';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get keepOrder => 'Keep order';

  @override
  String get language => 'Language';

  @override
  String get latestOrders => 'Latest orders';

  @override
  String get lightMode => 'Light';

  @override
  String get loading => 'Loading';

  @override
  String get loginSubtitle =>
      'Sign in with the store admin account to manage Matjary.';

  @override
  String get loginTitle => 'Admin sign in';

  @override
  String get lowStock => 'Running low';

  @override
  String get lowStockHint => 'Active products with 5 or fewer in stock.';

  @override
  String get networkError =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get noOrdersMatch => 'No orders match this filter or search.';

  @override
  String get noOrdersYet => 'No orders yet. New orders will show up here.';

  @override
  String get noTrackingYet =>
      'No tracking yet. It starts when the order is confirmed.';

  @override
  String get notAdminError =>
      'This account is not an admin, so the order was not changed.';

  @override
  String get notAuthorizedBody =>
      'This account is a regular customer account and cannot open the admin dashboard. Sign out and use the admin account.';

  @override
  String get notAuthorizedTitle => 'Not authorized';

  @override
  String get notConfiguredError => 'The dashboard is not configured yet.';

  @override
  String get offers => 'Offers';

  @override
  String get orderDetailsLoadError => 'Could not load this order.';

  @override
  String get orderItems => 'Order items';

  @override
  String get orderNotFound => 'This order no longer exists.';

  @override
  String get orderNotPaidError =>
      'This online order has not been paid yet, so it cannot be confirmed.';

  @override
  String get orderNotes => 'Order notes';

  @override
  String orderStatusUpdated(String status) {
    return 'Order is now: $status';
  }

  @override
  String get orders => 'Orders';

  @override
  String get ordersByStatus => 'Orders by status';

  @override
  String get ordersLoadError => 'Could not load the orders.';

  @override
  String get ordersSubtitle =>
      'Every store order, newest first. Open one to move it through confirmation, preparation, shipping and delivery.';

  @override
  String get ordersToday => 'Orders today';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get overview => 'Overview';

  @override
  String get overviewLoadError => 'Could not load the overview numbers.';

  @override
  String get overviewSubtitle =>
      'Today and this month at a glance. Sales exclude cancelled orders.';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get paymentAndTotals => 'Payment and totals';

  @override
  String get paymentCancelled => 'Cancelled';

  @override
  String get paymentCard => 'Card';

  @override
  String get paymentCashOnDelivery => 'Cash on delivery';

  @override
  String get paymentFailed => 'Failed';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentPending => 'Pending';

  @override
  String get paymentRefunded => 'Refunded';

  @override
  String get paymentStatus => 'Payment status';

  @override
  String get paymentWallet => 'Wallet';

  @override
  String get pendingOrders => 'Awaiting confirmation';

  @override
  String get phone => 'Phone';

  @override
  String get products => 'Products';

  @override
  String get promoCode => 'Promo code';

  @override
  String quantityShort(int count) {
    return '× $count';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Try again';

  @override
  String get salesLast14Days => 'Sales, last 14 days';

  @override
  String get salesThisMonth => 'Sales this month';

  @override
  String get salesToday => 'Sales today';

  @override
  String get searchOrdersHint => 'Search by customer name or order number';

  @override
  String get setupBody =>
      'The dashboard was started without its Supabase settings. Run it with the SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY dart-defines, then reload.';

  @override
  String get setupTitle => 'Setup required';

  @override
  String get shipping => 'Shipping';

  @override
  String get shippingFee => 'Shipping';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusPending => 'Awaiting confirmation';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusShipped => 'Out for delivery';

  @override
  String get stockHealthy => 'All active products have healthy stock.';

  @override
  String stockLeft(int count) {
    return '$count in stock';
  }

  @override
  String get street => 'Street';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get theme => 'Theme';

  @override
  String get total => 'Total';

  @override
  String get trackingCancelled => 'Cancelled';

  @override
  String get trackingDelivered => 'Delivered';

  @override
  String get trackingOnTheWay => 'Courier on the way';

  @override
  String get trackingPending => 'Waiting for the store';

  @override
  String get trackingPreparing => 'Being prepared';
}
