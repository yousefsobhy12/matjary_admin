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
  String get activate => 'Activate';

  @override
  String get activeProducts => 'Active';

  @override
  String get addImages => 'Add images';

  @override
  String get addProduct => 'Add product';

  @override
  String get addVariant => 'Add variant';

  @override
  String get addressNotes => 'Address notes';

  @override
  String get adminAccount => 'Admin account';

  @override
  String get allCategories => 'All categories';

  @override
  String get allProducts => 'All';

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
  String get back => 'Back';

  @override
  String get backToOrders => 'Back to orders';

  @override
  String get backToProducts => 'Back to products';

  @override
  String get building => 'Building';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelOrderBody =>
      'Stock goes back and the customer sees the order as cancelled. This cannot be undone.';

  @override
  String get cancelOrderTitle => 'Cancel this order?';

  @override
  String get category => 'Category';

  @override
  String get categoryRequired => 'Choose a category.';

  @override
  String get city => 'City';

  @override
  String get compareAtPrice => 'Price before discount (EGP, optional)';

  @override
  String get compareAtPriceHint =>
      'Shown struck through in the app. Leave empty for no discount.';

  @override
  String get compareMustBeGreater =>
      'The price before discount must be higher than the price.';

  @override
  String get confirmCancelOrder => 'Yes, cancel it';

  @override
  String get confirmDeleteProduct => 'Yes, delete it';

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
  String get deactivate => 'Deactivate';

  @override
  String get delete => 'Delete';

  @override
  String get deleteImageBody =>
      'The image file is removed from the store permanently.';

  @override
  String get deleteImageTitle => 'Delete this image?';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String get deleteProductBody =>
      'The product, its variants and its images are removed permanently, including from customer carts and wishlists. If it has orders, deletion is refused and you can deactivate it instead.';

  @override
  String get deleteProductTitle => 'Delete this product?';

  @override
  String get deleteVariant => 'Delete variant';

  @override
  String get deleteVariantBody =>
      'The variant is removed permanently, including from customer carts. Past orders keep their snapshot.';

  @override
  String get deleteVariantTitle => 'Delete this variant?';

  @override
  String get deliveryTracking => 'Delivery tracking';

  @override
  String get descriptionAr => 'Description (Arabic)';

  @override
  String get descriptionEn => 'Description (English)';

  @override
  String get discardChanges => 'Discard changes';

  @override
  String get discount => 'Discount';

  @override
  String get duplicateValueError =>
      'That slug or SKU is already used by another product. Change the name and try again.';

  @override
  String get edit => 'Edit';

  @override
  String get editProduct => 'Edit product';

  @override
  String get editVariant => 'Edit variant';

  @override
  String get email => 'Email';

  @override
  String get english => 'English';

  @override
  String get estimatedDelivery => 'Estimated delivery';

  @override
  String get featured => 'Featured';

  @override
  String get floor => 'Floor';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get governorate => 'Governorate';

  @override
  String get imageCleanupFailed =>
      'Done, but some image files could not be removed from storage. They no longer show anywhere.';

  @override
  String get imageDeleted => 'Image deleted.';

  @override
  String get imageHint =>
      'JPG, PNG or WebP, up to 2 MB each. The first image is the main one in the app.';

  @override
  String get imageTooLarge =>
      'One of the images is larger than 2 MB and was not uploaded.';

  @override
  String get images => 'Images';

  @override
  String get imagesUploaded => 'Images uploaded.';

  @override
  String get inactiveProducts => 'Inactive';

  @override
  String get invalidCredentials => 'Email or password is incorrect.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidNumber => 'Enter a valid number.';

  @override
  String get invalidPrice => 'Price cannot be negative.';

  @override
  String get invalidProductDataError =>
      'Some values are not accepted. Check the price, discount and stock, then try again.';

  @override
  String get invalidTransitionError =>
      'The order cannot move to that status from where it is now. The page was refreshed.';

  @override
  String get isActiveProduct => 'Active in the store';

  @override
  String get isFeatured => 'Featured product';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get keepOrder => 'Keep order';

  @override
  String get keepProduct => 'Keep product';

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
  String get moveEarlier => 'Move earlier';

  @override
  String get moveLater => 'Move later';

  @override
  String get networkError =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get newProduct => 'New product';

  @override
  String get noOrdersMatch => 'No orders match this filter or search.';

  @override
  String get noOrdersYet => 'No orders yet. New orders will show up here.';

  @override
  String get noProductsMatch => 'No products match this filter or search.';

  @override
  String get noProductsYet => 'No products yet. Add the first one.';

  @override
  String get noTrackingYet =>
      'No tracking yet. It starts when the order is confirmed.';

  @override
  String get notAdminError =>
      'This account is not an admin, so the action was not performed.';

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
  String get price => 'Price (EGP)';

  @override
  String get priceDelta => 'Price difference (EGP)';

  @override
  String get priceDeltaHint =>
      'Added to the product price. Can be negative, but the final price cannot go below zero.';

  @override
  String get primaryImage => 'Main';

  @override
  String get productActivated => 'Product is now active in the store.';

  @override
  String get productActive => 'Active';

  @override
  String get productDeactivated =>
      'Product deactivated. It no longer shows in the app.';

  @override
  String get productDeleted => 'Product deleted.';

  @override
  String get productDetailsLoadError => 'Could not load this product.';

  @override
  String get productHasOrdersError =>
      'This product has orders, so it cannot be deleted. Deactivate it instead — it disappears from the app and stays here.';

  @override
  String get productInactive => 'Inactive';

  @override
  String get productNameAr => 'Name (Arabic)';

  @override
  String get productNameEn => 'Name (English)';

  @override
  String get productNotFound => 'This product no longer exists.';

  @override
  String get productSaved => 'Product saved.';

  @override
  String get products => 'Products';

  @override
  String get productsLoadError => 'Could not load the products.';

  @override
  String get productsSubtitle =>
      'The store catalog. Add and edit products, prices, stock, variants and images — changes appear in the Matjary app right away.';

  @override
  String get promoCode => 'Promo code';

  @override
  String quantityShort(int count) {
    return '× $count';
  }

  @override
  String get rememberMe => 'Remember me';

  @override
  String get refresh => 'Refresh';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get retry => 'Try again';

  @override
  String get salesLast14Days => 'Sales, last 14 days';

  @override
  String get salesThisMonth => 'Sales this month';

  @override
  String get salesToday => 'Sales today';

  @override
  String get saveFirstHint =>
      'Save the product first, then you can add variants here.';

  @override
  String get saveProduct => 'Save product';

  @override
  String get saveVariant => 'Save variant';

  @override
  String get searchOrdersHint => 'Search by customer name or order number';

  @override
  String get searchProductsHint => 'Search by product name';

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
  String get sku => 'SKU';

  @override
  String get slug => 'Slug';

  @override
  String get slugHint =>
      'Generated from the English name and kept stable after saving.';

  @override
  String get slugRequired =>
      'The English name must produce a slug (letters or numbers).';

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
  String get stock => 'Stock';

  @override
  String get stockHealthy => 'All active products have healthy stock.';

  @override
  String stockLeft(int count) {
    return '$count in stock';
  }

  @override
  String get stockMustBeNonNegative => 'Stock cannot be negative.';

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

  @override
  String get unsavedChangesBody =>
      'You changed the product but did not save. Leaving now loses those changes.';

  @override
  String get unsavedChangesTitle => 'Discard unsaved changes?';

  @override
  String get unsupportedImageType =>
      'Only JPG, PNG and WebP images are accepted.';

  @override
  String get variantActive => 'Active variant';

  @override
  String get variantColorAr => 'Color (Arabic, optional)';

  @override
  String get variantColorEn => 'Color (English, optional)';

  @override
  String get variantDeleted => 'Variant deleted.';

  @override
  String get variantNeedsSizeOrColor =>
      'Give the variant a size or an English color.';

  @override
  String get variantPriceNegative =>
      'Product price plus the difference cannot be below zero.';

  @override
  String get variantSaved => 'Variant saved.';

  @override
  String get variantSize => 'Size (optional)';

  @override
  String get variants => 'Variants';

  @override
  String variantsCount(int count) {
    return '$count variants';
  }

  @override
  String get searchMinChars => 'Type at least two characters to search';

  @override
  String get endOfProducts => 'You reached the end of the products';

  @override
  String get loadMoreFailed => 'Could not load more products';

  @override
  String get productSavedImagesFailed =>
      'Product saved, but the images could not be uploaded. Add them here and try again.';

  @override
  String get pickedImagesHint =>
      'These images upload when you save the product. The first one is the main image.';

  @override
  String get removePickedImage => 'Remove image';

  @override
  String get loadMoreProducts => 'Load more products';

  @override
  String imageUploadFailed(String detail) {
    return 'Image upload failed. Server said: $detail';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'Something went wrong: $detail';
  }

  @override
  String deletePromoBody(String code) {
    return 'The code $code is removed permanently. If it was used in orders, deletion is refused and you can deactivate it instead.';
  }

  @override
  String promoUsageLimited(int used, int limit) {
    return 'Used $used of $limit';
  }

  @override
  String promoUsageUnlimited(int used) {
    return 'Used $used times';
  }

  @override
  String minOrderShort(String amount) {
    return 'Min. order $amount';
  }

  @override
  String maxDiscountShort(String amount) {
    return 'Max. discount $amount';
  }

  @override
  String validFrom(String date) {
    return 'From $date';
  }

  @override
  String validUntil(String date) {
    return 'Until $date';
  }

  @override
  String promoPercentValue(String value) {
    return '$value% off';
  }

  @override
  String promoFixedValue(String amount) {
    return '$amount off';
  }

  @override
  String shippingRateSavedFor(String name) {
    return 'Shipping for $name saved. It applies to new orders.';
  }

  @override
  String get offersSubtitle =>
      'Promo codes customers can use in the Matjary app. Changes apply right away; a code that was used in orders can be deactivated but not deleted.';

  @override
  String get addPromoCode => 'Add promo code';

  @override
  String get editPromoCode => 'Edit promo code';

  @override
  String get searchPromoCodesHint => 'Search by code';

  @override
  String get allPromoCodes => 'All';

  @override
  String get activePromoCodes => 'Active';

  @override
  String get inactivePromoCodes => 'Inactive';

  @override
  String get noPromoCodesYet => 'No promo codes yet. Add the first one.';

  @override
  String get noPromoCodesMatch => 'No promo codes match this filter or search.';

  @override
  String get offersLoadError => 'Could not load the promo codes.';

  @override
  String get promoCodeHint => 'e.g. WELCOME10 — saved in uppercase';

  @override
  String get promoCodeRequired => 'Enter the code.';

  @override
  String get promoCodeInvalid =>
      'Use 3-32 letters, digits, dashes or underscores, with no spaces.';

  @override
  String get discountType => 'Discount type';

  @override
  String get discountPercent => 'Percentage';

  @override
  String get discountFixed => 'Fixed amount';

  @override
  String get discountValue => 'Discount value';

  @override
  String get percentOutOfRange => 'Percentage must be between 1 and 100.';

  @override
  String get fixedDiscountNotPositive => 'Discount must be more than zero.';

  @override
  String get minOrderAmount => 'Minimum order (EGP)';

  @override
  String get minOrderHint => 'Leave empty or 0 for no minimum.';

  @override
  String get minOrderNegative => 'Minimum order cannot be negative.';

  @override
  String get maxDiscountAmount => 'Maximum discount (EGP, optional)';

  @override
  String get maxDiscountHint =>
      'Caps the computed discount. Leave empty for no cap.';

  @override
  String get maxDiscountNotPositive =>
      'Maximum discount must be more than zero.';

  @override
  String get usageLimit => 'Usage limit (optional)';

  @override
  String get usageLimitHint => 'Total uses allowed. Leave empty for unlimited.';

  @override
  String get usageLimitNotPositive => 'Usage limit must be more than zero.';

  @override
  String get startsAt => 'Starts at (optional)';

  @override
  String get expiresAt => 'Expires at (optional)';

  @override
  String get dateNotSet => 'Not set';

  @override
  String get clearDate => 'Clear date';

  @override
  String get expiresNotAfterStarts => 'Expiry must be after the start date.';

  @override
  String get promoCodeActive => 'Code is active';

  @override
  String get savePromoCode => 'Save code';

  @override
  String get promoCreated => 'Promo code created. Customers can use it now.';

  @override
  String get promoUpdated => 'Promo code saved.';

  @override
  String get promoActivated => 'Promo code is now active.';

  @override
  String get promoDeactivated =>
      'Promo code deactivated. Customers can no longer use it.';

  @override
  String get promoDeleted => 'Promo code deleted.';

  @override
  String get deletePromoCode => 'Delete promo code';

  @override
  String get deletePromoTitle => 'Delete this promo code?';

  @override
  String get keepPromoCode => 'Keep code';

  @override
  String get confirmDeletePromo => 'Yes, delete it';

  @override
  String get promoHasOrdersError =>
      'This code was used in orders, so it cannot be deleted. Deactivate it instead — customers stop seeing it as valid and order history stays linked.';

  @override
  String get promoNotFoundError => 'This promo code no longer exists.';

  @override
  String get duplicatePromoCodeError =>
      'A code with this text already exists. Codes match regardless of letter case, so change the code and try again.';

  @override
  String get invalidOfferDataError =>
      'Some values are not accepted. Check the discount, limits and dates, then try again.';

  @override
  String get promoStatusActive => 'Active';

  @override
  String get promoStatusInactive => 'Inactive';

  @override
  String get promoStatusNotStarted => 'Not started yet';

  @override
  String get promoStatusExpired => 'Expired';

  @override
  String get promoStatusExhausted => 'Usage limit reached';

  @override
  String get shippingSubtitle =>
      'Shipping fee and delivery window per governorate. New fees apply to new orders only; deactivating a governorate stops customers ordering to it.';

  @override
  String get searchShippingHint => 'Search by governorate name';

  @override
  String get shippingLoadError => 'Could not load the shipping rates.';

  @override
  String get noShippingMatch => 'No governorates match this search.';

  @override
  String get editShippingRate => 'Edit shipping rate';

  @override
  String get shippingFeeEgp => 'Shipping fee (EGP)';

  @override
  String get feeNegative => 'Shipping fee cannot be negative.';

  @override
  String get minDeliveryDays => 'Delivery from (days)';

  @override
  String get maxDeliveryDays => 'Delivery to (days)';

  @override
  String get deliveryDaysNegative => 'Delivery days cannot be negative.';

  @override
  String get maxDaysBeforeMinDays =>
      'The last delivery day cannot be before the first.';

  @override
  String get shippingRateActive => 'Delivery to this governorate is active';

  @override
  String get shippingInactiveWarning =>
      'While inactive, customers cannot place orders to this governorate.';

  @override
  String get saveShippingRate => 'Save rate';

  @override
  String get invalidShippingDataError =>
      'Some values are not accepted. Check the fee and delivery days, then try again.';

  @override
  String deliveryWindow(int min, int max) {
    return '$min-$max days';
  }

  @override
  String deliveryWindowSameDay(int days) {
    return '$days days';
  }

  @override
  String get customersSubtitle =>
      'Registered store customers, newest first. Open one to see their addresses and orders. This section is read-only.';

  @override
  String get searchCustomersHint => 'Search by name or phone number';

  @override
  String get customersLoadError => 'Could not load the customers.';

  @override
  String get customerDetailsLoadError => 'Could not load this customer.';

  @override
  String get customerNotFound => 'This customer no longer exists.';

  @override
  String get noCustomersYet =>
      'No registered customers yet. Customers appear here after they create an account in the app.';

  @override
  String get noCustomersMatch => 'No customers match this search.';

  @override
  String get unnamedCustomer => 'Unnamed customer';

  @override
  String get phoneNotAdded => 'No phone number added';

  @override
  String get registeredAt => 'Registered';

  @override
  String get totalSpend => 'Total spend';

  @override
  String get totalSpendHint => 'Cancelled orders are excluded.';

  @override
  String get customerOrders => 'Customer orders';

  @override
  String get customerAddresses => 'Customer addresses';

  @override
  String get backToCustomers => 'Back to customers';

  @override
  String get defaultAddress => 'Default';

  @override
  String get noCustomerAddresses => 'This customer has no saved addresses yet.';

  @override
  String get noCustomerOrders => 'This customer has no orders yet.';

  @override
  String get lastOrder => 'Last order';

  @override
  String get totalCustomers => 'Total customers';

  @override
  String get allOrders => 'All orders';

  @override
  String get browseAsGuest => 'Browse as guest';

  @override
  String get guestHint =>
      'Try the dashboard with sample data, no sign-in needed.';

  @override
  String get demoBanner => 'Demo mode — sample data, changes are not saved';

  @override
  String get exitDemo => 'Exit demo mode';

  @override
  String get demoImageUploadUnavailable =>
      'Image upload is not available in demo mode.';
}
