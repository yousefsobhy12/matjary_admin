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
  String get addressNotes => 'ملاحظات العنوان';

  @override
  String get adminAccount => 'حساب الإدارة';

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
  String get building => 'عمارة';

  @override
  String get cancelOrderBody =>
      'المخزون هيرجع والعميل هيشوف الطلب ملغي. الخطوة دي مش هتتراجع.';

  @override
  String get cancelOrderTitle => 'تلغي الطلب ده؟';

  @override
  String get city => 'المدينة';

  @override
  String get comingSoonBody => 'القسم ده لسه بيتبني وهيشتغل في جلسة جاية.';

  @override
  String get comingSoonTitle => 'قريباً';

  @override
  String get confirmCancelOrder => 'أيوه، الغيه';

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
  String get deliveryTracking => 'تتبع التوصيل';

  @override
  String get discount => 'الخصم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get english => 'الإنجليزية';

  @override
  String get estimatedDelivery => 'التوصيل المتوقع';

  @override
  String get floor => 'دور';

  @override
  String get genericError => 'حصلت مشكلة. حاول تاني.';

  @override
  String get governorate => 'المحافظة';

  @override
  String get invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get invalidEmail => 'اكتب بريد إلكتروني صحيح.';

  @override
  String get invalidTransitionError =>
      'الطلب مش يقدر يروح للحالة دي من حالته الحالية. الصفحة اتحدثت.';

  @override
  String itemsCount(int count) {
    return '$count منتج';
  }

  @override
  String get keepOrder => 'خلي الطلب';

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
  String get networkError =>
      'مش قادرين نوصل للسيرفر. اتأكد من الاتصال وحاول تاني.';

  @override
  String get noOrdersMatch => 'مفيش طلبات مطابقة للفلتر أو البحث ده.';

  @override
  String get noOrdersYet => 'لسه مفيش طلبات. الطلبات الجديدة هتظهر هنا.';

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
  String get products => 'المنتجات';

  @override
  String get promoCode => 'كود الخصم';

  @override
  String quantityShort(int count) {
    return '× $count';
  }

  @override
  String get refresh => 'تحديث';

  @override
  String get retry => 'حاول تاني';

  @override
  String get salesLast14Days => 'مبيعات آخر 14 يوم';

  @override
  String get salesThisMonth => 'مبيعات الشهر';

  @override
  String get salesToday => 'مبيعات النهارده';

  @override
  String get searchOrdersHint => 'دوّر باسم العميل أو رقم الطلب';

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
  String get stockHealthy => 'كل المنتجات المفعّلة مخزونها كويس.';

  @override
  String stockLeft(int count) {
    return 'المتبقي $count';
  }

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
}
