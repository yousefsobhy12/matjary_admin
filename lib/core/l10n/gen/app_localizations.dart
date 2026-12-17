import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @actionCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get actionCancelOrder;

  /// No description provided for @actionConfirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get actionConfirmOrder;

  /// No description provided for @actionMarkDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark delivered'**
  String get actionMarkDelivered;

  /// No description provided for @actionShipOrder.
  ///
  /// In en, this message translates to:
  /// **'Ship order'**
  String get actionShipOrder;

  /// No description provided for @actionStartPreparing.
  ///
  /// In en, this message translates to:
  /// **'Start preparing'**
  String get actionStartPreparing;

  /// No description provided for @addressNotes.
  ///
  /// In en, this message translates to:
  /// **'Address notes'**
  String get addressNotes;

  /// No description provided for @adminAccount.
  ///
  /// In en, this message translates to:
  /// **'Admin account'**
  String get adminAccount;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allStatuses;

  /// No description provided for @apartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get apartment;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Matjary Admin'**
  String get appTitle;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @awaitingPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'This online order has not been paid yet, so it cannot be confirmed from here. Confirmation arrives automatically once payment succeeds.'**
  String get awaitingPaymentNote;

  /// No description provided for @backToOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to orders'**
  String get backToOrders;

  /// No description provided for @building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get building;

  /// No description provided for @cancelOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Stock goes back and the customer sees the order as cancelled. This cannot be undone.'**
  String get cancelOrderBody;

  /// No description provided for @cancelOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelOrderTitle;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This section is under construction and will light up in a later session.'**
  String get comingSoonBody;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @confirmCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel it'**
  String get confirmCancelOrder;

  /// No description provided for @courier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get courier;

  /// No description provided for @currencyEgp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyEgp;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @customerAndAddress.
  ///
  /// In en, this message translates to:
  /// **'Customer and address'**
  String get customerAndAddress;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// No description provided for @deliveryTracking.
  ///
  /// In en, this message translates to:
  /// **'Delivery tracking'**
  String get deliveryTracking;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @estimatedDelivery.
  ///
  /// In en, this message translates to:
  /// **'Estimated delivery'**
  String get estimatedDelivery;

  /// No description provided for @floor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floor;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @invalidTransitionError.
  ///
  /// In en, this message translates to:
  /// **'The order cannot move to that status from where it is now. The page was refreshed.'**
  String get invalidTransitionError;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get keepOrder;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @latestOrders.
  ///
  /// In en, this message translates to:
  /// **'Latest orders'**
  String get latestOrders;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the store admin account to manage Matjary.'**
  String get loginSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin sign in'**
  String get loginTitle;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get lowStock;

  /// No description provided for @lowStockHint.
  ///
  /// In en, this message translates to:
  /// **'Active products with 5 or fewer in stock.'**
  String get lowStockHint;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get networkError;

  /// No description provided for @noOrdersMatch.
  ///
  /// In en, this message translates to:
  /// **'No orders match this filter or search.'**
  String get noOrdersMatch;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet. New orders will show up here.'**
  String get noOrdersYet;

  /// No description provided for @noTrackingYet.
  ///
  /// In en, this message translates to:
  /// **'No tracking yet. It starts when the order is confirmed.'**
  String get noTrackingYet;

  /// No description provided for @notAdminError.
  ///
  /// In en, this message translates to:
  /// **'This account is not an admin, so the order was not changed.'**
  String get notAdminError;

  /// No description provided for @notAuthorizedBody.
  ///
  /// In en, this message translates to:
  /// **'This account is a regular customer account and cannot open the admin dashboard. Sign out and use the admin account.'**
  String get notAuthorizedBody;

  /// No description provided for @notAuthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not authorized'**
  String get notAuthorizedTitle;

  /// No description provided for @notConfiguredError.
  ///
  /// In en, this message translates to:
  /// **'The dashboard is not configured yet.'**
  String get notConfiguredError;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @orderDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this order.'**
  String get orderDetailsLoadError;

  /// No description provided for @orderItems.
  ///
  /// In en, this message translates to:
  /// **'Order items'**
  String get orderItems;

  /// No description provided for @orderNotFound.
  ///
  /// In en, this message translates to:
  /// **'This order no longer exists.'**
  String get orderNotFound;

  /// No description provided for @orderNotPaidError.
  ///
  /// In en, this message translates to:
  /// **'This online order has not been paid yet, so it cannot be confirmed.'**
  String get orderNotPaidError;

  /// No description provided for @orderNotes.
  ///
  /// In en, this message translates to:
  /// **'Order notes'**
  String get orderNotes;

  /// No description provided for @orderStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order is now: {status}'**
  String orderStatusUpdated(String status);

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @ordersByStatus.
  ///
  /// In en, this message translates to:
  /// **'Orders by status'**
  String get ordersByStatus;

  /// No description provided for @ordersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the orders.'**
  String get ordersLoadError;

  /// No description provided for @ordersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every store order, newest first. Open one to move it through confirmation, preparation, shipping and delivery.'**
  String get ordersSubtitle;

  /// No description provided for @ordersToday.
  ///
  /// In en, this message translates to:
  /// **'Orders today'**
  String get ordersToday;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @overviewLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the overview numbers.'**
  String get overviewLoadError;

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today and this month at a glance. Sales exclude cancelled orders.'**
  String get overviewSubtitle;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @paymentAndTotals.
  ///
  /// In en, this message translates to:
  /// **'Payment and totals'**
  String get paymentAndTotals;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get paymentCancelled;

  /// No description provided for @paymentCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentCard;

  /// No description provided for @paymentCashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get paymentCashOnDelivery;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get paymentFailed;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @paymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentPaid;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get paymentPending;

  /// No description provided for @paymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get paymentRefunded;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get paymentStatus;

  /// No description provided for @paymentWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get paymentWallet;

  /// No description provided for @pendingOrders.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get pendingOrders;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo code'**
  String get promoCode;

  /// No description provided for @quantityShort.
  ///
  /// In en, this message translates to:
  /// **'× {count}'**
  String quantityShort(int count);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @salesLast14Days.
  ///
  /// In en, this message translates to:
  /// **'Sales, last 14 days'**
  String get salesLast14Days;

  /// No description provided for @salesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales this month'**
  String get salesThisMonth;

  /// No description provided for @salesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales today'**
  String get salesToday;

  /// No description provided for @searchOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by customer name or order number'**
  String get searchOrdersHint;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'The dashboard was started without its Supabase settings. Run it with the SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY dart-defines, then reload.'**
  String get setupBody;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup required'**
  String get setupTitle;

  /// No description provided for @shipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// No description provided for @shippingFee.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shippingFee;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get statusPending;

  /// No description provided for @statusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get statusPreparing;

  /// No description provided for @statusShipped.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get statusShipped;

  /// No description provided for @stockHealthy.
  ///
  /// In en, this message translates to:
  /// **'All active products have healthy stock.'**
  String get stockHealthy;

  /// No description provided for @stockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String stockLeft(int count);

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @trackingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get trackingCancelled;

  /// No description provided for @trackingDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get trackingDelivered;

  /// No description provided for @trackingOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Courier on the way'**
  String get trackingOnTheWay;

  /// No description provided for @trackingPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the store'**
  String get trackingPending;

  /// No description provided for @trackingPreparing.
  ///
  /// In en, this message translates to:
  /// **'Being prepared'**
  String get trackingPreparing;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
