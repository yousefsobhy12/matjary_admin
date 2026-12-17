// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get adminAccount => 'Admin account';

  @override
  String get appTitle => 'Matjary Admin';

  @override
  String get arabic => 'Arabic';

  @override
  String get comingSoonBody =>
      'This section is under construction and will light up in a later session.';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get customers => 'Customers';

  @override
  String get darkMode => 'Dark';

  @override
  String get email => 'Email';

  @override
  String get english => 'English';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get invalidCredentials => 'Email or password is incorrect.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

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
  String get noOrdersYet => 'No orders yet. New orders will show up here.';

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
  String get orders => 'Orders';

  @override
  String get ordersByStatus => 'Orders by status';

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
  String get pendingOrders => 'Awaiting confirmation';

  @override
  String get products => 'Products';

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
  String get setupBody =>
      'The dashboard was started without its Supabase settings. Run it with the SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY dart-defines, then reload.';

  @override
  String get setupTitle => 'Setup required';

  @override
  String get shipping => 'Shipping';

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
  String get theme => 'Theme';
}
