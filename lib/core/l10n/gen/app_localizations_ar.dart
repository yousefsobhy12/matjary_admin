// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get adminAccount => 'حساب الإدارة';

  @override
  String get appTitle => 'إدارة متجري';

  @override
  String get arabic => 'العربية';

  @override
  String get comingSoonBody => 'القسم ده لسه بيتبني وهيشتغل في جلسة جاية.';

  @override
  String get comingSoonTitle => 'قريباً';

  @override
  String get customers => 'العملاء';

  @override
  String get darkMode => 'غامق';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get english => 'الإنجليزية';

  @override
  String get genericError => 'حصلت مشكلة. حاول تاني.';

  @override
  String get invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get invalidEmail => 'اكتب بريد إلكتروني صحيح.';

  @override
  String get language => 'اللغة';

  @override
  String get lightMode => 'فاتح';

  @override
  String get loading => 'جاري التحميل';

  @override
  String get loginSubtitle => 'سجّل الدخول بحساب إدارة المتجر عشان تدير متجري.';

  @override
  String get loginTitle => 'دخول الإدارة';

  @override
  String get networkError =>
      'مش قادرين نوصل للسيرفر. اتأكد من الاتصال وحاول تاني.';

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
  String get orders => 'الطلبات';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRequired => 'اكتب كلمة المرور.';

  @override
  String get products => 'المنتجات';

  @override
  String get setupBody =>
      'لوحة التحكم اشتغلت من غير إعدادات Supabase. شغّلها مع SUPABASE_URL و SUPABASE_PUBLISHABLE_KEY وبعدين حدّث الصفحة.';

  @override
  String get setupTitle => 'محتاج إعداد';

  @override
  String get shipping => 'الشحن';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get theme => 'المظهر';
}
