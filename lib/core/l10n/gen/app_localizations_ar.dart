// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get actionCancelOrder => 'إلغاء الطلب';

  @override
  String get actionConfirmOrder => 'تأكيد الطلب';

  @override
  String get actionMarkDelivered => 'تم التوصيل';

  @override
  String get actionShipOrder => 'شحن الطلب';

  @override
  String get actionStartPreparing => 'بدء التجهيز';

  @override
  String get activate => 'تفعيل';

  @override
  String get activeProducts => 'مفعّلة';

  @override
  String get addImages => 'إضافة صور';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get addVariant => 'إضافة متغير';

  @override
  String get addressNotes => 'ملاحظات العنوان';

  @override
  String get adminAccount => 'حساب الإدارة';

  @override
  String get allCategories => 'كل التصنيفات';

  @override
  String get allProducts => 'الكل';

  @override
  String get allStatuses => 'الكل';

  @override
  String get apartment => 'شقة';

  @override
  String get appTitle => 'إدارة متجري';

  @override
  String get arabic => 'العربية';

  @override
  String get awaitingPaymentNote =>
      'هذا الطلب عبر الإنترنت ولم يُدفع بعد، لذلك لا يمكن تأكيده من هنا. سيصل التأكيد تلقائياً فور نجاح الدفع.';

  @override
  String get back => 'عودة';

  @override
  String get backToOrders => 'العودة إلى الطلبات';

  @override
  String get backToProducts => 'العودة إلى المنتجات';

  @override
  String get building => 'المبنى';

  @override
  String get cancel => 'إلغاء';

  @override
  String get cancelOrderBody =>
      'ستُعاد المنتجات إلى المخزون وسيظهر الطلب للعميل بوصفه ملغياً. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cancelOrderTitle => 'هل تريد إلغاء هذا الطلب؟';

  @override
  String get category => 'التصنيف';

  @override
  String get categoryRequired => 'اختر تصنيفاً.';

  @override
  String get city => 'المدينة';

  @override
  String get compareAtPrice => 'السعر قبل الخصم (ج.م.، اختياري)';

  @override
  String get compareAtPriceHint =>
      'يظهر مشطوباً في التطبيق. اتركه فارغاً إذا لم يكن هناك خصم.';

  @override
  String get compareMustBeGreater =>
      'يجب أن يكون السعر قبل الخصم أعلى من السعر.';

  @override
  String get confirmCancelOrder => 'نعم، ألغِه';

  @override
  String get confirmDeleteProduct => 'نعم، احذفه';

  @override
  String get courier => 'المندوب';

  @override
  String get currencyEgp => 'ج.م.';

  @override
  String get customer => 'العميل';

  @override
  String get customerAndAddress => 'العميل والعنوان';

  @override
  String get customers => 'العملاء';

  @override
  String get darkMode => 'داكن';

  @override
  String get deactivate => 'إيقاف';

  @override
  String get delete => 'حذف';

  @override
  String get deleteImageBody => 'سيُحذف ملف الصورة من المتجر نهائياً.';

  @override
  String get deleteImageTitle => 'هل تريد حذف هذه الصورة؟';

  @override
  String get deleteProduct => 'حذف المنتج';

  @override
  String get deleteProductBody =>
      'سيُحذف المنتج ومتغيراته وصوره نهائياً، وكذلك من سلال العملاء وقوائم المفضلة لديهم. إذا كانت له طلبات، سيُرفض الحذف ويمكنك إيقاف تفعيله بدلاً من ذلك.';

  @override
  String get deleteProductTitle => 'هل تريد حذف هذا المنتج؟';

  @override
  String get deleteVariant => 'حذف المتغير';

  @override
  String get deleteVariantBody =>
      'سيُحذف المتغير نهائياً، وكذلك من سلال العملاء. تحتفظ الطلبات السابقة بنسختها.';

  @override
  String get deleteVariantTitle => 'هل تريد حذف هذا المتغير؟';

  @override
  String get deliveryTracking => 'تتبع التوصيل';

  @override
  String get descriptionAr => 'الوصف (بالعربية)';

  @override
  String get descriptionEn => 'الوصف (بالإنجليزية)';

  @override
  String get discardChanges => 'تجاهل التغييرات';

  @override
  String get discount => 'الخصم';

  @override
  String get duplicateValueError =>
      'قيمة slug أو SKU هذه مستخدمة في منتج آخر. غيّر الاسم وحاول مرة أخرى.';

  @override
  String get edit => 'تعديل';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get editVariant => 'تعديل المتغير';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get english => 'الإنجليزية';

  @override
  String get estimatedDelivery => 'التوصيل المتوقع';

  @override
  String get featured => 'مميز';

  @override
  String get floor => 'الطابق';

  @override
  String get genericError => 'حدثت مشكلة. حاول مرة أخرى.';

  @override
  String get governorate => 'المحافظة';

  @override
  String get imageCleanupFailed =>
      'تم، لكن تعذّر حذف بعض ملفات الصور من التخزين. لم تعد تظهر في أي مكان.';

  @override
  String get imageDeleted => 'تم حذف الصورة.';

  @override
  String get imageHint =>
      'JPG أو PNG أو WebP، بحد أقصى 2MB للصورة. الصورة الأولى هي الرئيسية في التطبيق.';

  @override
  String get imageTooLarge => 'إحدى الصور أكبر من 2MB، لذلك لم تُرفع.';

  @override
  String get images => 'الصور';

  @override
  String get imagesUploaded => 'تم رفع الصور.';

  @override
  String get inactiveProducts => 'موقوفة';

  @override
  String get invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get invalidEmail => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get invalidNumber => 'أدخل رقماً صحيحاً.';

  @override
  String get invalidPrice => 'لا يمكن أن يكون السعر سالباً.';

  @override
  String get invalidProductDataError =>
      'بعض القيم غير مقبولة. راجع السعر والخصم والمخزون وحاول مرة أخرى.';

  @override
  String get invalidTransitionError =>
      'لا يمكن نقل الطلب إلى هذه الحالة من حالته الحالية. تم تحديث الصفحة.';

  @override
  String get isActiveProduct => 'مفعّل في المتجر';

  @override
  String get isFeatured => 'منتج مميز';

  @override
  String itemsCount(int count) {
    return '$count منتج';
  }

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get keepOrder => 'الاحتفاظ بالطلب';

  @override
  String get keepProduct => 'الاحتفاظ بالمنتج';

  @override
  String get language => 'اللغة';

  @override
  String get latestOrders => 'أحدث الطلبات';

  @override
  String get lightMode => 'فاتح';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get loginSubtitle => 'سجّل الدخول بحساب إدارة المتجر لإدارة متجري.';

  @override
  String get loginTitle => 'تسجيل دخول الإدارة';

  @override
  String get lowStock => 'مخزون منخفض';

  @override
  String get lowStockHint => 'منتجات مفعّلة تبقّى منها 5 أو أقل.';

  @override
  String get moveEarlier => 'نقل إلى الأمام';

  @override
  String get moveLater => 'نقل إلى الخلف';

  @override
  String get networkError =>
      'تعذّر الوصول إلى الخادم. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get newProduct => 'منتج جديد';

  @override
  String get noOrdersMatch =>
      'لا توجد طلبات مطابقة لعامل التصفية أو البحث هذا.';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد. ستظهر الطلبات الجديدة هنا.';

  @override
  String get noProductsMatch =>
      'لا توجد منتجات مطابقة لعامل التصفية أو البحث هذا.';

  @override
  String get noProductsYet => 'لا توجد منتجات بعد. أضف أول منتج.';

  @override
  String get noTrackingYet => 'لا يوجد تتبع بعد. يبدأ عند تأكيد الطلب.';

  @override
  String get notAdminError =>
      'هذا الحساب ليس حساب إدارة، لذلك لم يُنفّذ الإجراء.';

  @override
  String get notAuthorizedBody =>
      'هذا حساب عميل عادي ولا يمكنه فتح لوحة التحكم. سجّل الخروج واستخدم حساب الإدارة.';

  @override
  String get notAuthorizedTitle => 'غير مصرح بالدخول';

  @override
  String get notConfiguredError => 'لوحة التحكم غير مهيأة بعد.';

  @override
  String get offers => 'العروض';

  @override
  String get orderDetailsLoadError => 'تعذّر تحميل هذا الطلب.';

  @override
  String get orderItems => 'منتجات الطلب';

  @override
  String get orderNotFound => 'هذا الطلب لم يعد موجوداً.';

  @override
  String get orderNotPaidError =>
      'هذا الطلب عبر الإنترنت ولم يُدفع بعد، لذلك لا يمكن تأكيده.';

  @override
  String get orderNotes => 'ملاحظات الطلب';

  @override
  String orderStatusUpdated(String status) {
    return 'أصبحت حالة الطلب: $status';
  }

  @override
  String get orders => 'الطلبات';

  @override
  String get ordersByStatus => 'الطلبات وفقاً للحالة';

  @override
  String get ordersLoadError => 'تعذّر تحميل الطلبات.';

  @override
  String get ordersSubtitle =>
      'كل طلبات المتجر، الأحدث أولاً. افتح أي طلب لنقله عبر المراحل: التأكيد، التجهيز، الشحن، التوصيل.';

  @override
  String get ordersToday => 'طلبات اليوم';

  @override
  String get outOfStock => 'نفد من المخزون';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get overviewLoadError => 'تعذّر تحميل أرقام النظرة العامة.';

  @override
  String get overviewSubtitle =>
      'اليوم وهذا الشهر في لمحة. المبيعات لا تشمل الطلبات الملغاة.';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRequired => 'أدخل كلمة المرور.';

  @override
  String get paymentAndTotals => 'الدفع والإجماليات';

  @override
  String get paymentCancelled => 'ملغي';

  @override
  String get paymentCard => 'بطاقة';

  @override
  String get paymentCashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get paymentFailed => 'فشل';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get paymentPaid => 'مدفوع';

  @override
  String get paymentPending => 'بانتظار الدفع';

  @override
  String get paymentRefunded => 'تم رد المبلغ';

  @override
  String get paymentStatus => 'حالة الدفع';

  @override
  String get paymentWallet => 'محفظة';

  @override
  String get pendingOrders => 'بانتظار التأكيد';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get price => 'السعر (ج.م.)';

  @override
  String get priceDelta => 'فرق السعر (ج.م.)';

  @override
  String get priceDeltaHint =>
      'يُضاف إلى سعر المنتج. يمكن أن يكون سالباً، لكن لا يمكن أن يقل السعر النهائي عن صفر.';

  @override
  String get primaryImage => 'رئيسية';

  @override
  String get productActivated => 'أصبح المنتج مفعّلاً في المتجر.';

  @override
  String get productActive => 'مفعّل';

  @override
  String get productDeactivated => 'تم إيقاف المنتج. لن يظهر في التطبيق.';

  @override
  String get productDeleted => 'تم حذف المنتج.';

  @override
  String get productDetailsLoadError => 'تعذّر تحميل هذا المنتج.';

  @override
  String get productHasOrdersError =>
      'لهذا المنتج طلبات، لذلك لا يمكن حذفه. أوقف تفعيله بدلاً من ذلك — سيختفي من التطبيق وسيبقى موجوداً هنا.';

  @override
  String get productInactive => 'موقوف';

  @override
  String get productNameAr => 'الاسم (بالعربية)';

  @override
  String get productNameEn => 'الاسم (بالإنجليزية)';

  @override
  String get productNotFound => 'هذا المنتج لم يعد موجوداً.';

  @override
  String get productSaved => 'تم حفظ المنتج.';

  @override
  String get products => 'المنتجات';

  @override
  String get productsLoadError => 'تعذّر تحميل المنتجات.';

  @override
  String get productsSubtitle =>
      'دليل منتجات المتجر. أضف وعدّل المنتجات والأسعار والمخزون والمتغيرات والصور — يظهر التغيير في تطبيق Matjary فوراً.';

  @override
  String get promoCode => 'رمز الخصم';

  @override
  String quantityShort(int count) {
    return '× $count';
  }

  @override
  String get rememberMe => 'تذكّرني';

  @override
  String get refresh => 'تحديث';

  @override
  String get requiredField => 'هذا الحقل مطلوب.';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get salesLast14Days => 'مبيعات آخر 14 يوماً';

  @override
  String get salesThisMonth => 'مبيعات هذا الشهر';

  @override
  String get salesToday => 'مبيعات اليوم';

  @override
  String get saveFirstHint =>
      'احفظ المنتج أولاً، وبعد ذلك يمكنك إضافة متغيرات من هنا.';

  @override
  String get saveProduct => 'حفظ المنتج';

  @override
  String get saveVariant => 'حفظ المتغير';

  @override
  String get searchOrdersHint => 'ابحث باسم العميل أو رقم الطلب';

  @override
  String get searchProductsHint => 'ابحث باسم المنتج';

  @override
  String get setupBody =>
      'بدأت لوحة التحكم من دون إعدادات Supabase. شغّلها مع SUPABASE_URL وSUPABASE_PUBLISHABLE_KEY ثم حدّث الصفحة.';

  @override
  String get setupTitle => 'يلزم الإعداد';

  @override
  String get shipping => 'الشحن';

  @override
  String get shippingFee => 'رسوم الشحن';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get sku => 'SKU';

  @override
  String get slug => 'Slug';

  @override
  String get slugHint => 'يُولّد من الاسم الإنجليزي ويبقى ثابتاً بعد الحفظ.';

  @override
  String get slugRequired =>
      'يجب أن ينتج الاسم الإنجليزي قيمة slug (حروفاً أو أرقاماً).';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get statusConfirmed => 'تم التأكيد';

  @override
  String get statusDelivered => 'تم التوصيل';

  @override
  String get statusPending => 'بانتظار التأكيد';

  @override
  String get statusPreparing => 'قيد التجهيز';

  @override
  String get statusShipped => 'تم الشحن';

  @override
  String get stock => 'المخزون';

  @override
  String get stockHealthy => 'مخزون كل المنتجات المفعّلة جيد.';

  @override
  String stockLeft(int count) {
    return 'المتبقي $count';
  }

  @override
  String get stockMustBeNonNegative => 'لا يمكن أن يكون المخزون سالباً.';

  @override
  String get street => 'الشارع';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get theme => 'المظهر';

  @override
  String get total => 'الإجمالي';

  @override
  String get trackingCancelled => 'ملغي';

  @override
  String get trackingDelivered => 'تم التوصيل';

  @override
  String get trackingOnTheWay => 'المندوب في الطريق';

  @override
  String get trackingPending => 'بانتظار المتجر';

  @override
  String get trackingPreparing => 'قيد التجهيز';

  @override
  String get unsavedChangesBody =>
      'غيّرت في المنتج ولم تحفظ. إذا غادرت الآن فستضيع هذه التغييرات.';

  @override
  String get unsavedChangesTitle => 'هل تريد تجاهل التغييرات غير المحفوظة؟';

  @override
  String get unsupportedImageType => 'الصور المقبولة هي JPG وPNG وWebP فقط.';

  @override
  String get variantActive => 'المتغير مفعّل';

  @override
  String get variantColorAr => 'اللون (بالعربية، اختياري)';

  @override
  String get variantColorEn => 'اللون (بالإنجليزية، اختياري)';

  @override
  String get variantDeleted => 'تم حذف المتغير.';

  @override
  String get variantNeedsSizeOrColor =>
      'أعطِ المتغير مقاساً أو لوناً بالإنجليزية.';

  @override
  String get variantPriceNegative =>
      'لا يمكن أن يقل سعر المنتج مضافاً إليه الفرق عن صفر.';

  @override
  String get variantSaved => 'تم حفظ المتغير.';

  @override
  String get variantSize => 'المقاس (اختياري)';

  @override
  String get variants => 'المتغيرات';

  @override
  String variantsCount(int count) {
    return '$count متغير';
  }

  @override
  String get searchMinChars => 'اكتب حرفين على الأقل لبدء البحث';

  @override
  String get endOfProducts => 'وصلت إلى نهاية المنتجات';

  @override
  String get loadMoreFailed => 'تعذّر تحميل المزيد من المنتجات';

  @override
  String get productSavedImagesFailed =>
      'تم حفظ المنتج، لكن تعذّر رفع الصور. أضفها من هنا وحاول مرة أخرى.';

  @override
  String get pickedImagesHint =>
      'ستُرفع هذه الصور عند حفظ المنتج. الصورة الأولى هي الرئيسية.';

  @override
  String get removePickedImage => 'إزالة الصورة';

  @override
  String get loadMoreProducts => 'تحميل المزيد من المنتجات';

  @override
  String imageUploadFailed(String detail) {
    return 'فشل رفع الصورة. رد الخادم: $detail';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'حدثت مشكلة: $detail';
  }

  @override
  String deletePromoBody(String code) {
    return 'سيُحذف الرمز $code نهائياً. إذا استُخدم في طلبات، سيُرفض الحذف ويمكنك إيقافه بدلاً من ذلك.';
  }

  @override
  String promoUsageLimited(int used, int limit) {
    return 'مرات الاستخدام: $used من $limit';
  }

  @override
  String promoUsageUnlimited(int used) {
    return 'مرات الاستخدام: $used';
  }

  @override
  String minOrderShort(String amount) {
    return 'الحد الأدنى $amount';
  }

  @override
  String maxDiscountShort(String amount) {
    return 'الحد الأقصى للخصم $amount';
  }

  @override
  String validFrom(String date) {
    return 'من $date';
  }

  @override
  String validUntil(String date) {
    return 'حتى $date';
  }

  @override
  String promoPercentValue(String value) {
    return 'خصم $value%';
  }

  @override
  String promoFixedValue(String amount) {
    return 'خصم $amount';
  }

  @override
  String shippingRateSavedFor(String name) {
    return 'تم حفظ شحن $name. يُطبّق على الطلبات الجديدة.';
  }

  @override
  String get offersSubtitle =>
      'رموز الخصم التي يمكن للعملاء استخدامها في تطبيق Matjary. يُطبّق التغيير فوراً، والرمز الذي استُخدم في طلبات يمكن إيقافه لكن لا يمكن حذفه.';

  @override
  String get addPromoCode => 'إضافة رمز خصم';

  @override
  String get editPromoCode => 'تعديل رمز الخصم';

  @override
  String get searchPromoCodesHint => 'ابحث بالرمز';

  @override
  String get allPromoCodes => 'الكل';

  @override
  String get activePromoCodes => 'مفعّلة';

  @override
  String get inactivePromoCodes => 'موقوفة';

  @override
  String get noPromoCodesYet => 'لا توجد رموز خصم بعد. أضف أول رمز.';

  @override
  String get noPromoCodesMatch =>
      'لا توجد رموز خصم مطابقة لعامل التصفية أو البحث هذا.';

  @override
  String get offersLoadError => 'تعذّر تحميل رموز الخصم.';

  @override
  String get promoCodeHint => 'مثال: WELCOME10 — يُحفظ بأحرف كبيرة';

  @override
  String get promoCodeRequired => 'أدخل الرمز.';

  @override
  String get promoCodeInvalid =>
      'استخدم من 3 إلى 32 حرفاً أو رقماً أو شرطة أو شرطة سفلية، من دون مسافات.';

  @override
  String get discountType => 'نوع الخصم';

  @override
  String get discountPercent => 'نسبة مئوية';

  @override
  String get discountFixed => 'قيمة ثابتة';

  @override
  String get discountValue => 'قيمة الخصم';

  @override
  String get percentOutOfRange => 'يجب أن تكون النسبة بين 1 و100.';

  @override
  String get fixedDiscountNotPositive => 'يجب أن يكون الخصم أكبر من صفر.';

  @override
  String get minOrderAmount => 'الحد الأدنى للطلب (ج.م.)';

  @override
  String get minOrderHint => 'اتركه فارغاً أو صفراً إذا لم يكن هناك حد أدنى.';

  @override
  String get minOrderNegative => 'لا يمكن أن يكون الحد الأدنى للطلب سالباً.';

  @override
  String get maxDiscountAmount => 'الحد الأقصى للخصم (ج.م.، اختياري)';

  @override
  String get maxDiscountHint =>
      'يحدد أقصى خصم يُحتسب. اتركه فارغاً إذا لم يكن هناك حد أقصى.';

  @override
  String get maxDiscountNotPositive =>
      'يجب أن يكون الحد الأقصى للخصم أكبر من صفر.';

  @override
  String get usageLimit => 'حد الاستخدام (اختياري)';

  @override
  String get usageLimitHint =>
      'إجمالي عدد مرات الاستخدام المسموحة. اتركه فارغاً لعدم وجود حد.';

  @override
  String get usageLimitNotPositive => 'يجب أن يكون حد الاستخدام أكبر من صفر.';

  @override
  String get startsAt => 'يبدأ في (اختياري)';

  @override
  String get expiresAt => 'ينتهي في (اختياري)';

  @override
  String get dateNotSet => 'غير محدد';

  @override
  String get clearDate => 'مسح التاريخ';

  @override
  String get expiresNotAfterStarts =>
      'يجب أن يكون تاريخ الانتهاء بعد تاريخ البداية.';

  @override
  String get promoCodeActive => 'الرمز مفعّل';

  @override
  String get savePromoCode => 'حفظ الرمز';

  @override
  String get promoCreated => 'تم إنشاء رمز الخصم. يمكن للعملاء استخدامه الآن.';

  @override
  String get promoUpdated => 'تم حفظ رمز الخصم.';

  @override
  String get promoActivated => 'أصبح رمز الخصم مفعّلاً.';

  @override
  String get promoDeactivated =>
      'تم إيقاف رمز الخصم. لن يتمكن العملاء من استخدامه.';

  @override
  String get promoDeleted => 'تم حذف رمز الخصم.';

  @override
  String get deletePromoCode => 'حذف رمز الخصم';

  @override
  String get deletePromoTitle => 'هل تريد حذف رمز الخصم هذا؟';

  @override
  String get keepPromoCode => 'الاحتفاظ بالرمز';

  @override
  String get confirmDeletePromo => 'نعم، احذفه';

  @override
  String get promoHasOrdersError =>
      'استُخدم هذا الرمز في طلبات، لذلك لا يمكن حذفه. أوقفه بدلاً من الحذف — سيتوقف العملاء عن استخدامه وسيبقى تاريخ الطلبات مرتبطاً به.';

  @override
  String get promoNotFoundError => 'رمز الخصم هذا لم يعد موجوداً.';

  @override
  String get duplicatePromoCodeError =>
      'يوجد رمز بالنص نفسه بالفعل. تتطابق الرموز من دون حساسية لحالة الأحرف، لذا غيّر الرمز وحاول مرة أخرى.';

  @override
  String get invalidOfferDataError =>
      'بعض القيم غير مقبولة. راجع الخصم والحدود والتواريخ وحاول مرة أخرى.';

  @override
  String get promoStatusActive => 'مفعّل';

  @override
  String get promoStatusInactive => 'موقوف';

  @override
  String get promoStatusNotStarted => 'لم يبدأ بعد';

  @override
  String get promoStatusExpired => 'منتهي';

  @override
  String get promoStatusExhausted => 'بلغ حد الاستخدام';

  @override
  String get shippingSubtitle =>
      'سعر الشحن ومدة التوصيل لكل محافظة. تُطبّق الأسعار الجديدة على الطلبات الجديدة فقط، وإيقاف محافظة يمنع العملاء من الطلب إليها.';

  @override
  String get searchShippingHint => 'ابحث باسم المحافظة';

  @override
  String get shippingLoadError => 'تعذّر تحميل أسعار الشحن.';

  @override
  String get noShippingMatch => 'لا توجد محافظات مطابقة لهذا البحث.';

  @override
  String get editShippingRate => 'تعديل سعر الشحن';

  @override
  String get shippingFeeEgp => 'سعر الشحن (ج.م.)';

  @override
  String get feeNegative => 'لا يمكن أن يكون سعر الشحن سالباً.';

  @override
  String get minDeliveryDays => 'التوصيل من (أيام)';

  @override
  String get maxDeliveryDays => 'التوصيل حتى (أيام)';

  @override
  String get deliveryDaysNegative => 'لا يمكن أن تكون أيام التوصيل سالبة.';

  @override
  String get maxDaysBeforeMinDays =>
      'لا يمكن أن يكون آخر يوم توصيل قبل أول يوم.';

  @override
  String get shippingRateActive => 'التوصيل إلى هذه المحافظة مفعّل';

  @override
  String get shippingInactiveWarning =>
      'أثناء الإيقاف، لن يتمكن العملاء من إنشاء طلبات إلى هذه المحافظة.';

  @override
  String get saveShippingRate => 'حفظ السعر';

  @override
  String get invalidShippingDataError =>
      'بعض القيم غير مقبولة. راجع السعر وأيام التوصيل وحاول مرة أخرى.';

  @override
  String deliveryWindow(int min, int max) {
    return '$min-$max أيام';
  }

  @override
  String deliveryWindowSameDay(int days) {
    return '$days أيام';
  }

  @override
  String get customersSubtitle =>
      'عملاء المتجر المسجلون، الأحدث تسجيلاً أولاً. افتح أي عميل لعرض عناوينه وطلباته. هذا القسم للقراءة فقط.';

  @override
  String get searchCustomersHint => 'ابحث بالاسم أو رقم الهاتف';

  @override
  String get customersLoadError => 'تعذّر تحميل العملاء.';

  @override
  String get customerDetailsLoadError => 'تعذّر تحميل هذا العميل.';

  @override
  String get customerNotFound => 'هذا العميل لم يعد موجوداً.';

  @override
  String get noCustomersYet =>
      'لا يوجد عملاء مسجلون بعد. سيظهر العملاء هنا بعد إنشاء حساباتهم في التطبيق.';

  @override
  String get noCustomersMatch => 'لا يوجد عملاء مطابقون لهذا البحث.';

  @override
  String get unnamedCustomer => 'عميل من دون اسم';

  @override
  String get phoneNotAdded => 'لم يُضف رقم هاتف';

  @override
  String get registeredAt => 'تاريخ التسجيل';

  @override
  String get totalSpend => 'إجمالي المشتريات';

  @override
  String get totalSpendHint => 'لا يشمل الطلبات الملغاة.';

  @override
  String get customerOrders => 'طلبات العميل';

  @override
  String get customerAddresses => 'عناوين العميل';

  @override
  String get backToCustomers => 'العودة إلى العملاء';

  @override
  String get defaultAddress => 'الافتراضي';

  @override
  String get noCustomerAddresses => 'لا توجد عناوين محفوظة لهذا العميل بعد.';

  @override
  String get noCustomerOrders => 'لا توجد طلبات لهذا العميل بعد.';

  @override
  String get lastOrder => 'آخر طلب';

  @override
  String get totalCustomers => 'إجمالي العملاء';

  @override
  String get allOrders => 'كل الطلبات';

  @override
  String get browseAsGuest => 'تصفح كزائر';

  @override
  String get guestHint => 'جرّب لوحة التحكم ببيانات وهمية من دون تسجيل الدخول.';

  @override
  String get demoBanner => 'وضع تجريبي — البيانات وهمية ولا تُحفظ';

  @override
  String get exitDemo => 'الخروج من الوضع التجريبي';

  @override
  String get demoImageUploadUnavailable =>
      'رفع الصور غير متاح في الوضع التجريبي.';
}
