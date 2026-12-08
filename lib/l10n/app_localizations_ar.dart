// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppL10nAr extends AppL10n {
  AppL10nAr([String locale = 'ar']) : super(locale);

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginUsername => 'اسم المستخدم';

  @override
  String get loginPassword => 'كلمة المرور';

  @override
  String get loginSubmit => 'دخول';

  @override
  String get loginUsernameRequired => 'اكتب اسم المستخدم';

  @override
  String get loginPasswordRequired => 'اكتب كلمة المرور';

  @override
  String homeGreeting(String name) {
    return 'أهلاً، $name';
  }

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeLogout => 'خروج';

  @override
  String get homeCompany => 'الشركة';

  @override
  String get homeBranch => 'الفرع';

  @override
  String get homeCurrency => 'العملة';

  @override
  String get homeSessionId => 'رقم الجلسة';

  @override
  String get commonRetry => 'حاول تاني';

  @override
  String get commonOffline => 'مفيش اتصال بالإنترنت';

  @override
  String get errorOffline => 'مفيش اتصال بالإنترنت، اتأكد من الشبكة';

  @override
  String get errorNetwork => 'في مشكلة في الاتصال بالسيرفر';

  @override
  String get errorSessionExpired => 'انتهت الجلسة، سجّل دخول تاني';

  @override
  String get errorInvalidCredentials => 'اسم المستخدم أو كلمة المرور غير صحيحة';

  @override
  String get errorServer => 'حصل خطأ من السيرفر';

  @override
  String get errorUnexpected => 'حصل خطأ غير متوقع';

  @override
  String get test => 'تجريبي';

  @override
  String get themeDay => 'نهار هادي';

  @override
  String get themeNight => 'ليل هادي';

  @override
  String get posCurrentOrder => 'الطلب الحالي';

  @override
  String get posOrderEmpty => 'الطلب فاضي';

  @override
  String get posOrderEmptyHint => 'دوس على أي صنف من المنيو عشان يتضاف';

  @override
  String posItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف',
      few: '$count أصناف',
      two: 'صنفين',
      one: 'صنف واحد',
      zero: 'مفيش أصناف',
    );
    return '$_temp0';
  }

  @override
  String get posSubtotal => 'الإجمالي الفرعي';

  @override
  String posService(int percent) {
    return 'خدمة $percent٪';
  }

  @override
  String posVat(int percent) {
    return 'ضريبة القيمة المضافة $percent٪';
  }

  @override
  String get posTotal => 'الإجمالي';

  @override
  String get posPay => 'ادفع';

  @override
  String get posHold => 'تعليق';

  @override
  String get posClear => 'مسح';

  @override
  String get posClearConfirmTitle => 'نمسح الطلب؟';

  @override
  String get posClearConfirmBody => 'كل الأصناف هتتشال من الطلب الحالي.';

  @override
  String get posCancel => 'إلغاء';

  @override
  String get posHeldOrders => 'الطلبات المعلّقة';

  @override
  String get posHeldEmpty => 'مفيش طلبات معلّقة';

  @override
  String get posResume => 'كمّل الطلب';

  @override
  String get posDiscard => 'حذف';

  @override
  String get posOrderHeld => 'الطلب اتعلّق — تقدر ترجعله من الطلبات المعلّقة';

  @override
  String get posPaymentTitle => 'الدفع';

  @override
  String get posCash => 'كاش';

  @override
  String get posCard => 'كارت';

  @override
  String get posReceived => 'المبلغ المستلم';

  @override
  String get posChange => 'الباقي';

  @override
  String get posExact => 'بالظبط';

  @override
  String get posConfirmPayment => 'تأكيد الدفع';

  @override
  String get posAmountTooLow => 'المبلغ أقل من الإجمالي';

  @override
  String get posCardHint => 'مرّر الكارت على الماكينة، وبعد ما تتم أكّد هنا.';

  @override
  String posPaidMessage(String number) {
    return 'اتدفع طلب رقم $number';
  }

  @override
  String posPaidWithChange(String number, String change) {
    return 'اتدفع طلب رقم $number — الباقي $change';
  }

  @override
  String get posCurrency => 'ج.م';

  @override
  String get posMenuEmpty => 'مفيش أصناف في القسم ده';

  @override
  String get posMenuError => 'مقدرناش نحمّل المنيو';
}
