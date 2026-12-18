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
  String get addVariant => 'إضافة variant';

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
      'الطلب ده أونلاين ولسه ما اتدفعش، فمش هيتأكد من هنا. التأكيد هييجي لوحده أول ما الدفع ينجح.';

  @override
  String get backToOrders => 'رجوع للطلبات';

  @override
  String get backToProducts => 'رجوع للمنتجات';

  @override
  String get building => 'عمارة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get cancelOrderBody =>
      'المخزون هيرجع والعميل هيشوف الطلب ملغي. الخطوة دي مش هتتراجع.';

  @override
  String get cancelOrderTitle => 'تلغي الطلب ده؟';

  @override
  String get category => 'التصنيف';

  @override
  String get categoryRequired => 'اختار تصنيف.';

  @override
  String get city => 'المدينة';

  @override
  String get comingSoonBody => 'القسم ده لسه بيتبني وهيشتغل في جلسة جاية.';

  @override
  String get comingSoonTitle => 'قريباً';

  @override
  String get compareAtPrice => 'السعر قبل الخصم (ج.م.، اختياري)';

  @override
  String get compareAtPriceHint =>
      'بيظهر مشطوب في التطبيق. سيبه فاضي لو مفيش خصم.';

  @override
  String get compareMustBeGreater => 'السعر قبل الخصم لازم يبقى أعلى من السعر.';

  @override
  String get confirmCancelOrder => 'أيوه، الغيه';

  @override
  String get confirmDeleteProduct => 'أيوه، احذفه';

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
  String get darkMode => 'غامق';

  @override
  String get deactivate => 'إيقاف';

  @override
  String get delete => 'حذف';

  @override
  String get deleteImageBody => 'ملف الصورة هيتمسح من المتجر نهائياً.';

  @override
  String get deleteImageTitle => 'تحذف الصورة دي؟';

  @override
  String get deleteProduct => 'حذف المنتج';

  @override
  String get deleteProductBody =>
      'المنتج والـ variants والصور هيتمسحوا نهائياً، وكمان من سلال ومفضلات العملاء. لو له طلبات، الحذف هيترفض وتقدر توقّف تفعيله بدل كده.';

  @override
  String get deleteProductTitle => 'تحذف المنتج ده؟';

  @override
  String get deleteVariant => 'حذف الـ variant';

  @override
  String get deleteVariantBody =>
      'الـ variant هيتمسح نهائياً، وكمان من سلال العملاء. الطلبات القديمة محتفظة بنسختها.';

  @override
  String get deleteVariantTitle => 'تحذف الـ variant ده؟';

  @override
  String get deliveryTracking => 'تتبع التوصيل';

  @override
  String get descriptionAr => 'الوصف (عربي)';

  @override
  String get descriptionEn => 'الوصف (إنجليزي)';

  @override
  String get discardChanges => 'الغي التغييرات';

  @override
  String get discount => 'الخصم';

  @override
  String get duplicateValueError =>
      'الـ slug أو الـ SKU ده مستخدم في منتج تاني. غيّر الاسم وحاول تاني.';

  @override
  String get edit => 'تعديل';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get editVariant => 'تعديل الـ variant';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get english => 'الإنجليزية';

  @override
  String get estimatedDelivery => 'التوصيل المتوقع';

  @override
  String get featured => 'مميز';

  @override
  String get floor => 'دور';

  @override
  String get genericError => 'حصلت مشكلة. حاول تاني.';

  @override
  String get governorate => 'المحافظة';

  @override
  String get imageCleanupFailed =>
      'تمام، بس في ملفات صور ما اتمسحتش من التخزين. هي مش ظاهرة في أي حتة خلاص.';

  @override
  String get imageDeleted => 'الصورة اتحذفت.';

  @override
  String get imageHint =>
      'JPG أو PNG أو WebP، لحد 2MB للصورة. أول صورة هي الرئيسية في التطبيق.';

  @override
  String get imageTooLarge => 'في صورة أكبر من 2MB فما اترفعتش.';

  @override
  String get images => 'الصور';

  @override
  String get imagesUploaded => 'الصور اترفعت.';

  @override
  String get inactiveProducts => 'موقوفة';

  @override
  String get invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get invalidEmail => 'اكتب بريد إلكتروني صحيح.';

  @override
  String get invalidNumber => 'اكتب رقم صحيح.';

  @override
  String get invalidPrice => 'السعر مينفعش يبقى بالسالب.';

  @override
  String get invalidProductDataError =>
      'في قيم مش مقبولة. راجع السعر والخصم والمخزون وحاول تاني.';

  @override
  String get invalidTransitionError =>
      'الطلب مش يقدر يروح للحالة دي من حالته الحالية. الصفحة اتحدثت.';

  @override
  String get isActiveProduct => 'مفعّل في المتجر';

  @override
  String get isFeatured => 'منتج مميز';

  @override
  String itemsCount(int count) {
    return '$count منتج';
  }

  @override
  String get keepEditing => 'كمّل تعديل';

  @override
  String get keepOrder => 'خلي الطلب';

  @override
  String get keepProduct => 'خلي المنتج';

  @override
  String get language => 'اللغة';

  @override
  String get latestOrders => 'أحدث الطلبات';

  @override
  String get lightMode => 'فاتح';

  @override
  String get loading => 'جاري التحميل';

  @override
  String get loginSubtitle => 'سجّل الدخول بحساب إدارة المتجر عشان تدير متجري.';

  @override
  String get loginTitle => 'دخول الإدارة';

  @override
  String get lowStock => 'مخزون قرب يخلص';

  @override
  String get lowStockHint => 'منتجات مفعّلة المتبقي منها 5 أو أقل.';

  @override
  String get moveEarlier => 'قدّمها';

  @override
  String get moveLater => 'أخّرها';

  @override
  String get networkError =>
      'مش قادرين نوصل للسيرفر. اتأكد من الاتصال وحاول تاني.';

  @override
  String get newProduct => 'منتج جديد';

  @override
  String get noOrdersMatch => 'مفيش طلبات مطابقة للفلتر أو البحث ده.';

  @override
  String get noOrdersYet => 'لسه مفيش طلبات. الطلبات الجديدة هتظهر هنا.';

  @override
  String get noProductsMatch => 'مفيش منتجات مطابقة للفلتر أو البحث ده.';

  @override
  String get noProductsYet => 'لسه مفيش منتجات. ضيف أول منتج.';

  @override
  String get noTrackingYet => 'لسه مفيش تتبع. بيبدأ لما الطلب يتأكد.';

  @override
  String get notAdminError => 'الحساب ده مش أدمن، فالطلب ما اتغيرش.';

  @override
  String get notAuthorizedBody =>
      'الحساب ده حساب عميل عادي ومش يقدر يفتح لوحة التحكم. سجّل الخروج واستخدم حساب الإدارة.';

  @override
  String get notAuthorizedTitle => 'غير مصرح بالدخول';

  @override
  String get notConfiguredError => 'لوحة التحكم لسه مش مهيأة.';

  @override
  String get offers => 'العروض';

  @override
  String get orderDetailsLoadError => 'مش قادرين نحمّل الطلب ده.';

  @override
  String get orderItems => 'منتجات الطلب';

  @override
  String get orderNotFound => 'الطلب ده مش موجود.';

  @override
  String get orderNotPaidError =>
      'الطلب ده أونلاين ولسه ما اتدفعش، فمش هيتأكد.';

  @override
  String get orderNotes => 'ملاحظات الطلب';

  @override
  String orderStatusUpdated(String status) {
    return 'الطلب بقى: $status';
  }

  @override
  String get orders => 'الطلبات';

  @override
  String get ordersByStatus => 'الطلبات حسب الحالة';

  @override
  String get ordersLoadError => 'مش قادرين نحمّل الطلبات.';

  @override
  String get ordersSubtitle =>
      'كل طلبات المتجر، الأحدث أولاً. افتح أي طلب عشان تحركه: تأكيد، تجهيز، شحن، توصيل.';

  @override
  String get ordersToday => 'طلبات النهارده';

  @override
  String get outOfStock => 'خلص من المخزون';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get overviewLoadError => 'مش قادرين نحمّل أرقام النظرة العامة.';

  @override
  String get overviewSubtitle =>
      'النهارده والشهر ده في لمحة. المبيعات من غير الطلبات الملغية.';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRequired => 'اكتب كلمة المرور.';

  @override
  String get paymentAndTotals => 'الدفع والإجماليات';

  @override
  String get paymentCancelled => 'اتلغى';

  @override
  String get paymentCard => 'بطاقة';

  @override
  String get paymentCashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get paymentFailed => 'فشل';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get paymentPaid => 'اتدفع';

  @override
  String get paymentPending => 'بانتظار الدفع';

  @override
  String get paymentRefunded => 'اترد';

  @override
  String get paymentStatus => 'حالة الدفع';

  @override
  String get paymentWallet => 'محفظة';

  @override
  String get pendingOrders => 'بانتظار التأكيد';

  @override
  String get phone => 'التليفون';

  @override
  String get price => 'السعر (ج.م.)';

  @override
  String get priceDelta => 'فرق السعر (ج.م.)';

  @override
  String get priceDeltaHint =>
      'بيتزود على سعر المنتج. ينفع يبقى بالسالب، بس السعر النهائي مينفعش ينزل عن صفر.';

  @override
  String get primaryImage => 'رئيسية';

  @override
  String get productActivated => 'المنتج بقى مفعّل في المتجر.';

  @override
  String get productActive => 'مفعّل';

  @override
  String get productDeactivated => 'المنتج اتوقّف. مش هيظهر في التطبيق.';

  @override
  String get productDeleted => 'المنتج اتحذف.';

  @override
  String get productDetailsLoadError => 'مش قادرين نحمّل المنتج ده.';

  @override
  String get productHasOrdersError =>
      'المنتج ده له طلبات، فمش هيتحذف. وقّف تفعيله بدل كده — هيختفي من التطبيق ويفضل موجود هنا.';

  @override
  String get productInactive => 'موقوف';

  @override
  String get productNameAr => 'الاسم (عربي)';

  @override
  String get productNameEn => 'الاسم (إنجليزي)';

  @override
  String get productNotFound => 'المنتج ده مش موجود.';

  @override
  String get productSaved => 'المنتج اتحفظ.';

  @override
  String get products => 'المنتجات';

  @override
  String get productsLoadError => 'مش قادرين نحمّل المنتجات.';

  @override
  String get productsSubtitle =>
      'كتالوج المتجر. ضيف وعدّل المنتجات والأسعار والمخزون والـ variants والصور — التغيير بيظهر في تطبيق Matjary على طول.';

  @override
  String get promoCode => 'كود الخصم';

  @override
  String quantityShort(int count) {
    return '× $count';
  }

  @override
  String get refresh => 'تحديث';

  @override
  String get requiredField => 'الحقل ده مطلوب.';

  @override
  String get retry => 'حاول تاني';

  @override
  String get salesLast14Days => 'مبيعات آخر 14 يوم';

  @override
  String get salesThisMonth => 'مبيعات الشهر';

  @override
  String get salesToday => 'مبيعات النهارده';

  @override
  String get saveFirstHint =>
      'احفظ المنتج الأول، وبعدين تقدر تضيف variants من هنا.';

  @override
  String get saveProduct => 'حفظ المنتج';

  @override
  String get saveVariant => 'حفظ الـ variant';

  @override
  String get searchOrdersHint => 'دوّر باسم العميل أو رقم الطلب';

  @override
  String get searchProductsHint => 'دوّر باسم المنتج';

  @override
  String get setupBody =>
      'لوحة التحكم اشتغلت من غير إعدادات Supabase. شغّلها مع SUPABASE_URL و SUPABASE_PUBLISHABLE_KEY وبعدين حدّث الصفحة.';

  @override
  String get setupTitle => 'محتاج إعداد';

  @override
  String get shipping => 'الشحن';

  @override
  String get shippingFee => 'الشحن';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get sku => 'SKU';

  @override
  String get slug => 'Slug';

  @override
  String get slugHint => 'بيتولد من الاسم الإنجليزي وبيفضل ثابت بعد الحفظ.';

  @override
  String get slugRequired =>
      'الاسم الإنجليزي لازم يطلع منه slug (حروف أو أرقام).';

  @override
  String get statusCancelled => 'اتلغى';

  @override
  String get statusConfirmed => 'اتأكد';

  @override
  String get statusDelivered => 'اتسلّم';

  @override
  String get statusPending => 'بانتظار التأكيد';

  @override
  String get statusPreparing => 'بيتحضّر';

  @override
  String get statusShipped => 'خرج للتوصيل';

  @override
  String get stock => 'المخزون';

  @override
  String get stockHealthy => 'كل المنتجات المفعّلة مخزونها كويس.';

  @override
  String stockLeft(int count) {
    return 'المتبقي $count';
  }

  @override
  String get stockMustBeNonNegative => 'المخزون مينفعش يبقى بالسالب.';

  @override
  String get street => 'الشارع';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get theme => 'المظهر';

  @override
  String get total => 'الإجمالي';

  @override
  String get trackingCancelled => 'اتلغى';

  @override
  String get trackingDelivered => 'اتسلّم';

  @override
  String get trackingOnTheWay => 'المندوب في الطريق';

  @override
  String get trackingPending => 'بانتظار المتجر';

  @override
  String get trackingPreparing => 'بيتحضّر';

  @override
  String get unsavedChangesBody =>
      'غيّرت في المنتج وما حفظتش. لو مشيت دلوقتي التغييرات دي هتضيع.';

  @override
  String get unsavedChangesTitle => 'تلغي التغييرات اللي ما اتحفظتش؟';

  @override
  String get unsupportedImageType => 'الصور المقبولة JPG وPNG وWebP بس.';

  @override
  String get variantActive => 'Variant مفعّل';

  @override
  String get variantColorAr => 'اللون (عربي، اختياري)';

  @override
  String get variantColorEn => 'اللون (إنجليزي، اختياري)';

  @override
  String get variantDeleted => 'الـ variant اتحذف.';

  @override
  String get variantNeedsSizeOrColor =>
      'ادّي الـ variant مقاس أو لون بالإنجليزي.';

  @override
  String get variantPriceNegative =>
      'سعر المنتج زائد الفرق مينفعش ينزل عن صفر.';

  @override
  String get variantSaved => 'الـ variant اتحفظ.';

  @override
  String get variantSize => 'المقاس (اختياري)';

  @override
  String get variants => 'الـ Variants';

  @override
  String variantsCount(int count) {
    return '$count variant';
  }

  @override
  String get searchMinChars => 'اكتب حرفين على الأقل عشان يبدأ البحث';

  @override
  String get endOfProducts => 'وصلت لآخر المنتجات';

  @override
  String get loadMoreFailed => 'مش قادرين نحمّل منتجات أكتر';

  @override
  String get productSavedImagesFailed =>
      'المنتج اتحفظ، بس الصور ما اترفعتش. ضيفها من هنا وحاول تاني.';

  @override
  String get pickedImagesHint =>
      'الصور دي هتترفع لما تحفظ المنتج. أول صورة هي الرئيسية.';

  @override
  String get removePickedImage => 'شيل الصورة';

  @override
  String get loadMoreProducts => 'حمّل منتجات أكتر';

  @override
  String imageUploadFailed(String detail) {
    return 'رفع الصورة فشل. رد السيرفر: $detail';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'حصلت مشكلة: $detail';
  }

  @override
  String deletePromoBody(String code) {
    return 'الكود $code هيتحذف نهائياً. لو اتستخدم في طلبات، الحذف هيترفض وتقدر توقفه بدل كده.';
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
    return 'حد أدنى $amount';
  }

  @override
  String maxDiscountShort(String amount) {
    return 'حد أقصى للخصم $amount';
  }

  @override
  String validFrom(String date) {
    return 'من $date';
  }

  @override
  String validUntil(String date) {
    return 'لحد $date';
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
    return 'شحن $name اتحفظ. بيطبق على الطلبات الجديدة.';
  }

  @override
  String get offersSubtitle =>
      'أكواد الخصم اللي العملاء يقدروا يستخدموها في تطبيق Matjary. التغيير بيطبق على طول، والكود اللي اتستخدم في طلبات ينفع يتوقف بس ميتحذفش.';

  @override
  String get addPromoCode => 'إضافة كود خصم';

  @override
  String get editPromoCode => 'تعديل كود الخصم';

  @override
  String get searchPromoCodesHint => 'ابحث بالكود';

  @override
  String get allPromoCodes => 'الكل';

  @override
  String get activePromoCodes => 'مفعّلة';

  @override
  String get inactivePromoCodes => 'موقوفة';

  @override
  String get noPromoCodesYet => 'لسه مفيش أكواد خصم. ضيف أول كود.';

  @override
  String get noPromoCodesMatch => 'مفيش أكواد خصم مطابقة للفلتر أو البحث ده.';

  @override
  String get offersLoadError => 'مش قادرين نحمّل أكواد الخصم.';

  @override
  String get promoCodeHint => 'مثال: WELCOME10 — بيتحفظ بحروف كبيرة';

  @override
  String get promoCodeRequired => 'اكتب الكود.';

  @override
  String get promoCodeInvalid =>
      'استخدم من 3 لـ32 حرف أو رقم أو شرطة أو أندرسكور، من غير مسافات.';

  @override
  String get discountType => 'نوع الخصم';

  @override
  String get discountPercent => 'نسبة مئوية';

  @override
  String get discountFixed => 'قيمة ثابتة';

  @override
  String get discountValue => 'قيمة الخصم';

  @override
  String get percentOutOfRange => 'النسبة لازم تكون بين 1 و100.';

  @override
  String get fixedDiscountNotPositive => 'الخصم لازم يكون أكبر من صفر.';

  @override
  String get minOrderAmount => 'الحد الأدنى للطلب (جنيه)';

  @override
  String get minOrderHint => 'سيبه فاضي أو صفر لو مفيش حد أدنى.';

  @override
  String get minOrderNegative => 'الحد الأدنى للطلب ميقدرش يكون سالب.';

  @override
  String get maxDiscountAmount => 'الحد الأقصى للخصم (جنيه، اختياري)';

  @override
  String get maxDiscountHint =>
      'بيحدد أقصى خصم يتحسب. سيبه فاضي لو مفيش حد أقصى.';

  @override
  String get maxDiscountNotPositive =>
      'الحد الأقصى للخصم لازم يكون أكبر من صفر.';

  @override
  String get usageLimit => 'حد الاستخدام (اختياري)';

  @override
  String get usageLimitHint =>
      'إجمالي عدد مرات الاستخدام المسموحة. سيبه فاضي لو بدون حد.';

  @override
  String get usageLimitNotPositive => 'حد الاستخدام لازم يكون أكبر من صفر.';

  @override
  String get startsAt => 'يبدأ من (اختياري)';

  @override
  String get expiresAt => 'ينتهي في (اختياري)';

  @override
  String get dateNotSet => 'مش متحدد';

  @override
  String get clearDate => 'امسح التاريخ';

  @override
  String get expiresNotAfterStarts =>
      'تاريخ الانتهاء لازم يكون بعد تاريخ البداية.';

  @override
  String get promoCodeActive => 'الكود مفعّل';

  @override
  String get savePromoCode => 'حفظ الكود';

  @override
  String get promoCreated => 'كود الخصم اتعمل. العملاء يقدروا يستخدموه دلوقتي.';

  @override
  String get promoUpdated => 'كود الخصم اتحفظ.';

  @override
  String get promoActivated => 'كود الخصم بقى مفعّل.';

  @override
  String get promoDeactivated =>
      'كود الخصم اتوقف. العملاء مش هيقدروا يستخدموه.';

  @override
  String get promoDeleted => 'كود الخصم اتحذف.';

  @override
  String get deletePromoCode => 'حذف كود الخصم';

  @override
  String get deletePromoTitle => 'تحذف كود الخصم ده؟';

  @override
  String get keepPromoCode => 'خلي الكود';

  @override
  String get confirmDeletePromo => 'أيوه، احذفه';

  @override
  String get promoHasOrdersError =>
      'الكود ده اتستخدم في طلبات، فميقدرش يتحذف. وقّفه بدل الحذف — العملاء هيبطلوا يستخدموه وتاريخ الطلبات يفضل مربوط بيه.';

  @override
  String get promoNotFoundError => 'كود الخصم ده مبقاش موجود.';

  @override
  String get duplicatePromoCodeError =>
      'في كود بنفس النص موجود أصلاً. الأكواد بتتطابق من غير حساسية لحالة الحروف، فغيّر الكود وحاول تاني.';

  @override
  String get invalidOfferDataError =>
      'في قيم مش مقبولة. راجع الخصم والحدود والتواريخ وحاول تاني.';

  @override
  String get promoStatusActive => 'مفعّل';

  @override
  String get promoStatusInactive => 'موقوف';

  @override
  String get promoStatusNotStarted => 'لسه مبدأش';

  @override
  String get promoStatusExpired => 'منتهي';

  @override
  String get promoStatusExhausted => 'خلص حد الاستخدام';

  @override
  String get shippingSubtitle =>
      'سعر الشحن ومدة التوصيل لكل محافظة. الأسعار الجديدة بتطبق على الطلبات الجديدة بس، وإيقاف محافظة بيمنع العملاء يطلبوا عليها.';

  @override
  String get searchShippingHint => 'ابحث باسم المحافظة';

  @override
  String get shippingLoadError => 'مش قادرين نحمّل أسعار الشحن.';

  @override
  String get noShippingMatch => 'مفيش محافظات مطابقة للبحث ده.';

  @override
  String get editShippingRate => 'تعديل سعر الشحن';

  @override
  String get shippingFeeEgp => 'سعر الشحن (جنيه)';

  @override
  String get feeNegative => 'سعر الشحن ميقدرش يكون سالب.';

  @override
  String get minDeliveryDays => 'التوصيل من (أيام)';

  @override
  String get maxDeliveryDays => 'التوصيل لحد (أيام)';

  @override
  String get deliveryDaysNegative => 'أيام التوصيل متقدرش تكون سالبة.';

  @override
  String get maxDaysBeforeMinDays => 'آخر يوم توصيل ميقدرش يكون قبل أول يوم.';

  @override
  String get shippingRateActive => 'التوصيل للمحافظة دي مفعّل';

  @override
  String get shippingInactiveWarning =>
      'وهي موقوفة، العملاء مش هيقدروا يعملوا طلبات على المحافظة دي.';

  @override
  String get saveShippingRate => 'حفظ السعر';

  @override
  String get invalidShippingDataError =>
      'في قيم مش مقبولة. راجع السعر وأيام التوصيل وحاول تاني.';

  @override
  String deliveryWindow(int min, int max) {
    return '$min-$max أيام';
  }

  @override
  String deliveryWindowSameDay(int days) {
    return '$days أيام';
  }
}
