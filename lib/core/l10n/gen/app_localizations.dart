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

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @activeProducts.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeProducts;

  /// No description provided for @addImages.
  ///
  /// In en, this message translates to:
  /// **'Add images'**
  String get addImages;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @addVariant.
  ///
  /// In en, this message translates to:
  /// **'Add variant'**
  String get addVariant;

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

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allProducts;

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

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to orders'**
  String get backToOrders;

  /// No description provided for @backToProducts.
  ///
  /// In en, this message translates to:
  /// **'Back to products'**
  String get backToProducts;

  /// No description provided for @building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get building;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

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

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get categoryRequired;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @compareAtPrice.
  ///
  /// In en, this message translates to:
  /// **'Price before discount (EGP, optional)'**
  String get compareAtPrice;

  /// No description provided for @compareAtPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Shown struck through in the app. Leave empty for no discount.'**
  String get compareAtPriceHint;

  /// No description provided for @compareMustBeGreater.
  ///
  /// In en, this message translates to:
  /// **'The price before discount must be higher than the price.'**
  String get compareMustBeGreater;

  /// No description provided for @confirmCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel it'**
  String get confirmCancelOrder;

  /// No description provided for @confirmDeleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete it'**
  String get confirmDeleteProduct;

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

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteImageBody.
  ///
  /// In en, this message translates to:
  /// **'The image file is removed from the store permanently.'**
  String get deleteImageBody;

  /// No description provided for @deleteImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this image?'**
  String get deleteImageTitle;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProduct;

  /// No description provided for @deleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'The product, its variants and its images are removed permanently, including from customer carts and wishlists. If it has orders, deletion is refused and you can deactivate it instead.'**
  String get deleteProductBody;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this product?'**
  String get deleteProductTitle;

  /// No description provided for @deleteVariant.
  ///
  /// In en, this message translates to:
  /// **'Delete variant'**
  String get deleteVariant;

  /// No description provided for @deleteVariantBody.
  ///
  /// In en, this message translates to:
  /// **'The variant is removed permanently, including from customer carts. Past orders keep their snapshot.'**
  String get deleteVariantBody;

  /// No description provided for @deleteVariantTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this variant?'**
  String get deleteVariantTitle;

  /// No description provided for @deliveryTracking.
  ///
  /// In en, this message translates to:
  /// **'Delivery tracking'**
  String get deliveryTracking;

  /// No description provided for @descriptionAr.
  ///
  /// In en, this message translates to:
  /// **'Description (Arabic)'**
  String get descriptionAr;

  /// No description provided for @descriptionEn.
  ///
  /// In en, this message translates to:
  /// **'Description (English)'**
  String get descriptionEn;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get discardChanges;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @duplicateValueError.
  ///
  /// In en, this message translates to:
  /// **'That slug or SKU is already used by another product. Change the name and try again.'**
  String get duplicateValueError;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @editVariant.
  ///
  /// In en, this message translates to:
  /// **'Edit variant'**
  String get editVariant;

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

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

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

  /// No description provided for @imageCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Done, but some image files could not be removed from storage. They no longer show anywhere.'**
  String get imageCleanupFailed;

  /// No description provided for @imageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Image deleted.'**
  String get imageDeleted;

  /// No description provided for @imageHint.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or WebP, up to 2 MB each. The first image is the main one in the app.'**
  String get imageHint;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'One of the images is larger than 2 MB and was not uploaded.'**
  String get imageTooLarge;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get images;

  /// No description provided for @imagesUploaded.
  ///
  /// In en, this message translates to:
  /// **'Images uploaded.'**
  String get imagesUploaded;

  /// No description provided for @inactiveProducts.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveProducts;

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

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get invalidNumber;

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Price cannot be negative.'**
  String get invalidPrice;

  /// No description provided for @invalidProductDataError.
  ///
  /// In en, this message translates to:
  /// **'Some values are not accepted. Check the price, discount and stock, then try again.'**
  String get invalidProductDataError;

  /// No description provided for @invalidTransitionError.
  ///
  /// In en, this message translates to:
  /// **'The order cannot move to that status from where it is now. The page was refreshed.'**
  String get invalidTransitionError;

  /// No description provided for @isActiveProduct.
  ///
  /// In en, this message translates to:
  /// **'Active in the store'**
  String get isActiveProduct;

  /// No description provided for @isFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured product'**
  String get isFeatured;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get keepOrder;

  /// No description provided for @keepProduct.
  ///
  /// In en, this message translates to:
  /// **'Keep product'**
  String get keepProduct;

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

  /// No description provided for @moveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get moveEarlier;

  /// No description provided for @moveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get moveLater;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get networkError;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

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

  /// No description provided for @noProductsMatch.
  ///
  /// In en, this message translates to:
  /// **'No products match this filter or search.'**
  String get noProductsMatch;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Add the first one.'**
  String get noProductsYet;

  /// No description provided for @noTrackingYet.
  ///
  /// In en, this message translates to:
  /// **'No tracking yet. It starts when the order is confirmed.'**
  String get noTrackingYet;

  /// No description provided for @notAdminError.
  ///
  /// In en, this message translates to:
  /// **'This account is not an admin, so the action was not performed.'**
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

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price (EGP)'**
  String get price;

  /// No description provided for @priceDelta.
  ///
  /// In en, this message translates to:
  /// **'Price difference (EGP)'**
  String get priceDelta;

  /// No description provided for @priceDeltaHint.
  ///
  /// In en, this message translates to:
  /// **'Added to the product price. Can be negative, but the final price cannot go below zero.'**
  String get priceDeltaHint;

  /// No description provided for @primaryImage.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get primaryImage;

  /// No description provided for @productActivated.
  ///
  /// In en, this message translates to:
  /// **'Product is now active in the store.'**
  String get productActivated;

  /// No description provided for @productActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get productActive;

  /// No description provided for @productDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Product deactivated. It no longer shows in the app.'**
  String get productDeactivated;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted.'**
  String get productDeleted;

  /// No description provided for @productDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this product.'**
  String get productDetailsLoadError;

  /// No description provided for @productHasOrdersError.
  ///
  /// In en, this message translates to:
  /// **'This product has orders, so it cannot be deleted. Deactivate it instead — it disappears from the app and stays here.'**
  String get productHasOrdersError;

  /// No description provided for @productInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get productInactive;

  /// No description provided for @productNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get productNameAr;

  /// No description provided for @productNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get productNameEn;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product no longer exists.'**
  String get productNotFound;

  /// No description provided for @productSaved.
  ///
  /// In en, this message translates to:
  /// **'Product saved.'**
  String get productSaved;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @productsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the products.'**
  String get productsLoadError;

  /// No description provided for @productsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The store catalog. Add and edit products, prices, stock, variants and images — changes appear in the Matjary app right away.'**
  String get productsSubtitle;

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

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get requiredField;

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

  /// No description provided for @saveFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Save the product first, then you can add variants here.'**
  String get saveFirstHint;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get saveProduct;

  /// No description provided for @saveVariant.
  ///
  /// In en, this message translates to:
  /// **'Save variant'**
  String get saveVariant;

  /// No description provided for @searchOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by customer name or order number'**
  String get searchOrdersHint;

  /// No description provided for @searchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by product name'**
  String get searchProductsHint;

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

  /// No description provided for @sku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get sku;

  /// No description provided for @slug.
  ///
  /// In en, this message translates to:
  /// **'Slug'**
  String get slug;

  /// No description provided for @slugHint.
  ///
  /// In en, this message translates to:
  /// **'Generated from the English name and kept stable after saving.'**
  String get slugHint;

  /// No description provided for @slugRequired.
  ///
  /// In en, this message translates to:
  /// **'The English name must produce a slug (letters or numbers).'**
  String get slugRequired;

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

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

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

  /// No description provided for @stockMustBeNonNegative.
  ///
  /// In en, this message translates to:
  /// **'Stock cannot be negative.'**
  String get stockMustBeNonNegative;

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

  /// No description provided for @unsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'You changed the product but did not save. Leaving now loses those changes.'**
  String get unsavedChangesBody;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsupportedImageType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG and WebP images are accepted.'**
  String get unsupportedImageType;

  /// No description provided for @variantActive.
  ///
  /// In en, this message translates to:
  /// **'Active variant'**
  String get variantActive;

  /// No description provided for @variantColorAr.
  ///
  /// In en, this message translates to:
  /// **'Color (Arabic, optional)'**
  String get variantColorAr;

  /// No description provided for @variantColorEn.
  ///
  /// In en, this message translates to:
  /// **'Color (English, optional)'**
  String get variantColorEn;

  /// No description provided for @variantDeleted.
  ///
  /// In en, this message translates to:
  /// **'Variant deleted.'**
  String get variantDeleted;

  /// No description provided for @variantNeedsSizeOrColor.
  ///
  /// In en, this message translates to:
  /// **'Give the variant a size or an English color.'**
  String get variantNeedsSizeOrColor;

  /// No description provided for @variantPriceNegative.
  ///
  /// In en, this message translates to:
  /// **'Product price plus the difference cannot be below zero.'**
  String get variantPriceNegative;

  /// No description provided for @variantSaved.
  ///
  /// In en, this message translates to:
  /// **'Variant saved.'**
  String get variantSaved;

  /// No description provided for @variantSize.
  ///
  /// In en, this message translates to:
  /// **'Size (optional)'**
  String get variantSize;

  /// No description provided for @variants.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get variants;

  /// No description provided for @variantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} variants'**
  String variantsCount(int count);

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least two characters to search'**
  String get searchMinChars;

  /// No description provided for @endOfProducts.
  ///
  /// In en, this message translates to:
  /// **'You reached the end of the products'**
  String get endOfProducts;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more products'**
  String get loadMoreFailed;

  /// No description provided for @productSavedImagesFailed.
  ///
  /// In en, this message translates to:
  /// **'Product saved, but the images could not be uploaded. Add them here and try again.'**
  String get productSavedImagesFailed;

  /// No description provided for @pickedImagesHint.
  ///
  /// In en, this message translates to:
  /// **'These images upload when you save the product. The first one is the main image.'**
  String get pickedImagesHint;

  /// No description provided for @removePickedImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removePickedImage;

  /// No description provided for @loadMoreProducts.
  ///
  /// In en, this message translates to:
  /// **'Load more products'**
  String get loadMoreProducts;

  /// No description provided for @imageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Image upload failed. Server said: {detail}'**
  String imageUploadFailed(String detail);

  /// No description provided for @unexpectedErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {detail}'**
  String unexpectedErrorDetail(String detail);

  /// No description provided for @deletePromoBody.
  ///
  /// In en, this message translates to:
  /// **'The code {code} is removed permanently. If it was used in orders, deletion is refused and you can deactivate it instead.'**
  String deletePromoBody(String code);

  /// No description provided for @promoUsageLimited.
  ///
  /// In en, this message translates to:
  /// **'Used {used} of {limit}'**
  String promoUsageLimited(int used, int limit);

  /// No description provided for @promoUsageUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Used {used} times'**
  String promoUsageUnlimited(int used);

  /// No description provided for @minOrderShort.
  ///
  /// In en, this message translates to:
  /// **'Min. order {amount}'**
  String minOrderShort(String amount);

  /// No description provided for @maxDiscountShort.
  ///
  /// In en, this message translates to:
  /// **'Max. discount {amount}'**
  String maxDiscountShort(String amount);

  /// No description provided for @validFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String validFrom(String date);

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String validUntil(String date);

  /// No description provided for @promoPercentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}% off'**
  String promoPercentValue(String value);

  /// No description provided for @promoFixedValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String promoFixedValue(String amount);

  /// No description provided for @shippingRateSavedFor.
  ///
  /// In en, this message translates to:
  /// **'Shipping for {name} saved. It applies to new orders.'**
  String shippingRateSavedFor(String name);

  /// No description provided for @offersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Promo codes customers can use in the Matjary app. Changes apply right away; a code that was used in orders can be deactivated but not deleted.'**
  String get offersSubtitle;

  /// No description provided for @addPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Add promo code'**
  String get addPromoCode;

  /// No description provided for @editPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Edit promo code'**
  String get editPromoCode;

  /// No description provided for @searchPromoCodesHint.
  ///
  /// In en, this message translates to:
  /// **'Search by code'**
  String get searchPromoCodesHint;

  /// No description provided for @allPromoCodes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allPromoCodes;

  /// No description provided for @activePromoCodes.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activePromoCodes;

  /// No description provided for @inactivePromoCodes.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactivePromoCodes;

  /// No description provided for @noPromoCodesYet.
  ///
  /// In en, this message translates to:
  /// **'No promo codes yet. Add the first one.'**
  String get noPromoCodesYet;

  /// No description provided for @noPromoCodesMatch.
  ///
  /// In en, this message translates to:
  /// **'No promo codes match this filter or search.'**
  String get noPromoCodesMatch;

  /// No description provided for @offersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the promo codes.'**
  String get offersLoadError;

  /// No description provided for @promoCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. WELCOME10 — saved in uppercase'**
  String get promoCodeHint;

  /// No description provided for @promoCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the code.'**
  String get promoCodeRequired;

  /// No description provided for @promoCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 3-32 letters, digits, dashes or underscores, with no spaces.'**
  String get promoCodeInvalid;

  /// No description provided for @discountType.
  ///
  /// In en, this message translates to:
  /// **'Discount type'**
  String get discountType;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get discountPercent;

  /// No description provided for @discountFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get discountFixed;

  /// No description provided for @discountValue.
  ///
  /// In en, this message translates to:
  /// **'Discount value'**
  String get discountValue;

  /// No description provided for @percentOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Percentage must be between 1 and 100.'**
  String get percentOutOfRange;

  /// No description provided for @fixedDiscountNotPositive.
  ///
  /// In en, this message translates to:
  /// **'Discount must be more than zero.'**
  String get fixedDiscountNotPositive;

  /// No description provided for @minOrderAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum order (EGP)'**
  String get minOrderAmount;

  /// No description provided for @minOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty or 0 for no minimum.'**
  String get minOrderHint;

  /// No description provided for @minOrderNegative.
  ///
  /// In en, this message translates to:
  /// **'Minimum order cannot be negative.'**
  String get minOrderNegative;

  /// No description provided for @maxDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Maximum discount (EGP, optional)'**
  String get maxDiscountAmount;

  /// No description provided for @maxDiscountHint.
  ///
  /// In en, this message translates to:
  /// **'Caps the computed discount. Leave empty for no cap.'**
  String get maxDiscountHint;

  /// No description provided for @maxDiscountNotPositive.
  ///
  /// In en, this message translates to:
  /// **'Maximum discount must be more than zero.'**
  String get maxDiscountNotPositive;

  /// No description provided for @usageLimit.
  ///
  /// In en, this message translates to:
  /// **'Usage limit (optional)'**
  String get usageLimit;

  /// No description provided for @usageLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Total uses allowed. Leave empty for unlimited.'**
  String get usageLimitHint;

  /// No description provided for @usageLimitNotPositive.
  ///
  /// In en, this message translates to:
  /// **'Usage limit must be more than zero.'**
  String get usageLimitNotPositive;

  /// No description provided for @startsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at (optional)'**
  String get startsAt;

  /// No description provided for @expiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires at (optional)'**
  String get expiresAt;

  /// No description provided for @dateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get dateNotSet;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @expiresNotAfterStarts.
  ///
  /// In en, this message translates to:
  /// **'Expiry must be after the start date.'**
  String get expiresNotAfterStarts;

  /// No description provided for @promoCodeActive.
  ///
  /// In en, this message translates to:
  /// **'Code is active'**
  String get promoCodeActive;

  /// No description provided for @savePromoCode.
  ///
  /// In en, this message translates to:
  /// **'Save code'**
  String get savePromoCode;

  /// No description provided for @promoCreated.
  ///
  /// In en, this message translates to:
  /// **'Promo code created. Customers can use it now.'**
  String get promoCreated;

  /// No description provided for @promoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Promo code saved.'**
  String get promoUpdated;

  /// No description provided for @promoActivated.
  ///
  /// In en, this message translates to:
  /// **'Promo code is now active.'**
  String get promoActivated;

  /// No description provided for @promoDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Promo code deactivated. Customers can no longer use it.'**
  String get promoDeactivated;

  /// No description provided for @promoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Promo code deleted.'**
  String get promoDeleted;

  /// No description provided for @deletePromoCode.
  ///
  /// In en, this message translates to:
  /// **'Delete promo code'**
  String get deletePromoCode;

  /// No description provided for @deletePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this promo code?'**
  String get deletePromoTitle;

  /// No description provided for @keepPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Keep code'**
  String get keepPromoCode;

  /// No description provided for @confirmDeletePromo.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete it'**
  String get confirmDeletePromo;

  /// No description provided for @promoHasOrdersError.
  ///
  /// In en, this message translates to:
  /// **'This code was used in orders, so it cannot be deleted. Deactivate it instead — customers stop seeing it as valid and order history stays linked.'**
  String get promoHasOrdersError;

  /// No description provided for @promoNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'This promo code no longer exists.'**
  String get promoNotFoundError;

  /// No description provided for @duplicatePromoCodeError.
  ///
  /// In en, this message translates to:
  /// **'A code with this text already exists. Codes match regardless of letter case, so change the code and try again.'**
  String get duplicatePromoCodeError;

  /// No description provided for @invalidOfferDataError.
  ///
  /// In en, this message translates to:
  /// **'Some values are not accepted. Check the discount, limits and dates, then try again.'**
  String get invalidOfferDataError;

  /// No description provided for @promoStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get promoStatusActive;

  /// No description provided for @promoStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get promoStatusInactive;

  /// No description provided for @promoStatusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get promoStatusNotStarted;

  /// No description provided for @promoStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get promoStatusExpired;

  /// No description provided for @promoStatusExhausted.
  ///
  /// In en, this message translates to:
  /// **'Usage limit reached'**
  String get promoStatusExhausted;

  /// No description provided for @shippingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shipping fee and delivery window per governorate. New fees apply to new orders only; deactivating a governorate stops customers ordering to it.'**
  String get shippingSubtitle;

  /// No description provided for @searchShippingHint.
  ///
  /// In en, this message translates to:
  /// **'Search by governorate name'**
  String get searchShippingHint;

  /// No description provided for @shippingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the shipping rates.'**
  String get shippingLoadError;

  /// No description provided for @noShippingMatch.
  ///
  /// In en, this message translates to:
  /// **'No governorates match this search.'**
  String get noShippingMatch;

  /// No description provided for @editShippingRate.
  ///
  /// In en, this message translates to:
  /// **'Edit shipping rate'**
  String get editShippingRate;

  /// No description provided for @shippingFeeEgp.
  ///
  /// In en, this message translates to:
  /// **'Shipping fee (EGP)'**
  String get shippingFeeEgp;

  /// No description provided for @feeNegative.
  ///
  /// In en, this message translates to:
  /// **'Shipping fee cannot be negative.'**
  String get feeNegative;

  /// No description provided for @minDeliveryDays.
  ///
  /// In en, this message translates to:
  /// **'Delivery from (days)'**
  String get minDeliveryDays;

  /// No description provided for @maxDeliveryDays.
  ///
  /// In en, this message translates to:
  /// **'Delivery to (days)'**
  String get maxDeliveryDays;

  /// No description provided for @deliveryDaysNegative.
  ///
  /// In en, this message translates to:
  /// **'Delivery days cannot be negative.'**
  String get deliveryDaysNegative;

  /// No description provided for @maxDaysBeforeMinDays.
  ///
  /// In en, this message translates to:
  /// **'The last delivery day cannot be before the first.'**
  String get maxDaysBeforeMinDays;

  /// No description provided for @shippingRateActive.
  ///
  /// In en, this message translates to:
  /// **'Delivery to this governorate is active'**
  String get shippingRateActive;

  /// No description provided for @shippingInactiveWarning.
  ///
  /// In en, this message translates to:
  /// **'While inactive, customers cannot place orders to this governorate.'**
  String get shippingInactiveWarning;

  /// No description provided for @saveShippingRate.
  ///
  /// In en, this message translates to:
  /// **'Save rate'**
  String get saveShippingRate;

  /// No description provided for @invalidShippingDataError.
  ///
  /// In en, this message translates to:
  /// **'Some values are not accepted. Check the fee and delivery days, then try again.'**
  String get invalidShippingDataError;

  /// No description provided for @deliveryWindow.
  ///
  /// In en, this message translates to:
  /// **'{min}-{max} days'**
  String deliveryWindow(int min, int max);

  /// No description provided for @deliveryWindowSameDay.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String deliveryWindowSameDay(int days);

  /// No description provided for @customersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Registered store customers, newest first. Open one to see their addresses and orders. This section is read-only.'**
  String get customersSubtitle;

  /// No description provided for @searchCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone number'**
  String get searchCustomersHint;

  /// No description provided for @customersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the customers.'**
  String get customersLoadError;

  /// No description provided for @customerDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this customer.'**
  String get customerDetailsLoadError;

  /// No description provided for @customerNotFound.
  ///
  /// In en, this message translates to:
  /// **'This customer no longer exists.'**
  String get customerNotFound;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No registered customers yet. Customers appear here after they create an account in the app.'**
  String get noCustomersYet;

  /// No description provided for @noCustomersMatch.
  ///
  /// In en, this message translates to:
  /// **'No customers match this search.'**
  String get noCustomersMatch;

  /// No description provided for @unnamedCustomer.
  ///
  /// In en, this message translates to:
  /// **'Unnamed customer'**
  String get unnamedCustomer;

  /// No description provided for @phoneNotAdded.
  ///
  /// In en, this message translates to:
  /// **'No phone number added'**
  String get phoneNotAdded;

  /// No description provided for @registeredAt.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get registeredAt;

  /// No description provided for @totalSpend.
  ///
  /// In en, this message translates to:
  /// **'Total spend'**
  String get totalSpend;

  /// No description provided for @totalSpendHint.
  ///
  /// In en, this message translates to:
  /// **'Cancelled orders are excluded.'**
  String get totalSpendHint;

  /// No description provided for @customerOrders.
  ///
  /// In en, this message translates to:
  /// **'Customer orders'**
  String get customerOrders;

  /// No description provided for @customerAddresses.
  ///
  /// In en, this message translates to:
  /// **'Customer addresses'**
  String get customerAddresses;

  /// No description provided for @backToCustomers.
  ///
  /// In en, this message translates to:
  /// **'Back to customers'**
  String get backToCustomers;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultAddress;

  /// No description provided for @noCustomerAddresses.
  ///
  /// In en, this message translates to:
  /// **'This customer has no saved addresses yet.'**
  String get noCustomerAddresses;

  /// No description provided for @noCustomerOrders.
  ///
  /// In en, this message translates to:
  /// **'This customer has no orders yet.'**
  String get noCustomerOrders;

  /// No description provided for @lastOrder.
  ///
  /// In en, this message translates to:
  /// **'Last order'**
  String get lastOrder;

  /// No description provided for @totalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total customers'**
  String get totalCustomers;

  /// No description provided for @allOrders.
  ///
  /// In en, this message translates to:
  /// **'All orders'**
  String get allOrders;

  /// No description provided for @browseAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browse as guest'**
  String get browseAsGuest;

  /// No description provided for @guestHint.
  ///
  /// In en, this message translates to:
  /// **'Try the dashboard with sample data, no sign-in needed.'**
  String get guestHint;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo mode — sample data, changes are not saved'**
  String get demoBanner;

  /// No description provided for @exitDemo.
  ///
  /// In en, this message translates to:
  /// **'Exit demo mode'**
  String get exitDemo;

  /// No description provided for @demoImageUploadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image upload is not available in demo mode.'**
  String get demoImageUploadUnavailable;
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
