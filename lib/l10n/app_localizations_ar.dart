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
  String get errorInvalidCredentials =>
      'كود الشركة أو اسم المستخدم أو كلمة المرور غير صحيحة';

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
  String get posPay => 'الدفع';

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
  String get posOrderHeld => 'الطلب اتعلّق — تلاقيه في تبويب الطلبات';

  @override
  String get posPaymentTitle => 'الدفع';

  @override
  String get posChange => 'الباقي';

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

  @override
  String get navMenu => 'القائمة';

  @override
  String get navPos => 'نقطة البيع';

  @override
  String get navTables => 'الطاولات';

  @override
  String get navOrders => 'الطلبات';

  @override
  String get navAppearance => 'المظهر';

  @override
  String get navLanguage => 'اللغة';

  @override
  String get posSearchHint => 'ابحث باسم الصنف أو الكود';

  @override
  String get posCategories => 'الأقسام';

  @override
  String posSearchResults(int count) {
    return 'نتايج البحث ($count)';
  }

  @override
  String get posNewOrder => 'طلب جديد';

  @override
  String get posChooseType => 'اختار نوع الطلب عشان نبدأ';

  @override
  String get posTypeTakeaway => 'تيك أواي';

  @override
  String get posTypeDineIn => 'صالة';

  @override
  String get posTypeDelivery => 'توصيل';

  @override
  String get posTypeTakeawayHint => 'الزبون هياخد الطلب معاه';

  @override
  String get posTypeDineInHint => 'على ترابيزة في المكان — عليه خدمة';

  @override
  String get posTypeDeliveryHint => 'يتوصّل لعنوان العميل';

  @override
  String posOrderNumber(String number) {
    return 'طلب ⁦#$number⁩';
  }

  @override
  String get posCustomerSearch => 'بحث عميل';

  @override
  String get posAddCustomer => 'عميل جديد';

  @override
  String get posRemoveCustomer => 'شيل العميل';

  @override
  String posPayAmount(String amount) {
    return 'الدفع · $amount';
  }

  @override
  String get posBasePrice => 'السعر الأساسي';

  @override
  String get posQuantity => 'الكمية';

  @override
  String get posNotes => 'ملاحظات التحضير';

  @override
  String get posNotesHint => 'مثلاً: من غير بصل، سكر خفيف';

  @override
  String posSaveWithPrice(String price) {
    return 'حفظ · $price';
  }

  @override
  String get posDeleteItem => 'حذف الصنف';

  @override
  String get posClose => 'قفل';

  @override
  String get posCustomerSearchHint => 'اسم العميل أو رقم الموبايل';

  @override
  String get posNoCustomers => 'مفيش عملاء بالبحث ده';

  @override
  String get posCustomerFullName => 'الاسم بالكامل';

  @override
  String get posCustomerPhone => 'رقم الموبايل';

  @override
  String get posCustomerBirthday => 'عيد الميلاد';

  @override
  String get posCustomerAnniversary => 'ذكرى سنوية';

  @override
  String get posCustomerAddress => 'العنوان';

  @override
  String get posCustomerNotes => 'ملاحظات';

  @override
  String get posOptional => 'اختياري';

  @override
  String posStepOf(int step, int total) {
    return 'خطوة $step من $total';
  }

  @override
  String get posNext => 'التالي';

  @override
  String get posBack => 'رجوع';

  @override
  String get posSave => 'حفظ';

  @override
  String get posNameRequired => 'اكتب اسم العميل';

  @override
  String get posPhoneInvalid => 'رقم الموبايل لازم يبقى 10 أرقام ويبدأ بـ 1';

  @override
  String get posPaid => 'المدفوع';

  @override
  String get posRemaining => 'المتبقي';

  @override
  String get posPaymentMethod => 'طريقة الدفع';

  @override
  String get posAmount => 'المبلغ';

  @override
  String get posFullAmount => 'المبلغ كله';

  @override
  String posAddPayment(String amount, String method) {
    return 'إضافة $amount · $method';
  }

  @override
  String get posPayments => 'الدفعات';

  @override
  String get posNoPayments => 'لسه مفيش دفعات';

  @override
  String get posBackToOrder => 'رجوع للطلب';

  @override
  String get posCompleteOrder => 'قفل الطلب';

  @override
  String posRemainingAmount(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String posChangeDue(String amount) {
    return 'الباقي للزبون $amount';
  }

  @override
  String get posOverpayNonCash =>
      'المبلغ أكبر من المتبقي — الكاش بس اللي بيرجّع باقي';

  @override
  String get posOrderSummary => 'ملخص الطلب';

  @override
  String get posCompletedOrders => 'الطلبات المدفوعة';

  @override
  String get posNoCompleted => 'لسه مفيش طلبات اتدفعت في الوردية دي';

  @override
  String get posNoOrders => 'مفيش طلبات لسه';

  @override
  String get posNoOrdersHint => 'الطلبات المعلّقة والمدفوعة هتظهر هنا';

  @override
  String get loginWelcome => 'أهلاً بيك';

  @override
  String get loginSubtitle => 'سجّل دخولك عشان تبدأ الوردية';

  @override
  String get loginTagline => 'نقطة بيع هادية وسريعة لمطعمك';

  @override
  String get loginFeatureMenu => 'منيو بالأقسام والإضافات';

  @override
  String get loginFeaturePayments => 'دفع مقسّم على كذا طريقة';

  @override
  String get loginFeatureCustomers => 'عملاء وعناوين للتوصيل';

  @override
  String get loginCompany => 'كود الشركة';

  @override
  String get loginCompanyRequired => 'اكتب كود الشركة';

  @override
  String get errorConflict => 'حد تاني عدّل نفس الطلب — حمّله تاني';

  @override
  String get posCardNetwork => 'شبكة الكارت';

  @override
  String get posReference => 'رقم العملية';

  @override
  String posTableNumber(String number) {
    return 'ترابيزة ⁦$number⁩';
  }

  @override
  String get posPickTable => 'اختار ترابيزة';

  @override
  String get posChooseTable => 'اختار الترابيزة';

  @override
  String get posRefresh => 'تحديث';

  @override
  String get posNoTables => 'مفيش ترابيزات متسجلة للفرع ده';

  @override
  String get posTableFree => 'فاضية';

  @override
  String get posTableBusy => 'مشغولة';

  @override
  String get posTableReserved => 'محجوزة';

  @override
  String get posTableBlocked => 'مقفولة';

  @override
  String get posServiceLabel => 'الخدمة';

  @override
  String get posVatLabel => 'الضريبة';

  @override
  String get posDeliveryFee => 'التوصيل';

  @override
  String get posTaxAtPayment => 'الخدمة والضريبة بتتحسب عند الدفع';

  @override
  String get posNeedsCustomer =>
      'الدليفري محتاج عميل بعنوان — اختار العميل الأول';

  @override
  String get posRetryHint => 'اتأكد إن السيرفر شغال وجرّب تاني';

  @override
  String get shiftOpenTitle => 'افتح الوردية';

  @override
  String get shiftOpenHint =>
      'مفيش وردية مفتوحة على الفرع. اختار الجهاز واكتب العهدة اللي في الدرج.';

  @override
  String get shiftTerminal => 'الجهاز';

  @override
  String get shiftNoTerminals => 'مفيش أجهزة كاشير متسجلة للفرع';

  @override
  String get shiftOpeningFloat => 'العهدة (جنيه)';

  @override
  String get shiftOpeningFloatHint => 'الفلوس اللي في الدرج أول الوردية';

  @override
  String get shiftNoPermission => 'حسابك مش مسموح له يفتح وردية — كلّم المدير';

  @override
  String get shiftOpenAction => 'افتح الوردية';

  @override
  String get companyTitle => 'سجّل كود الشركة';

  @override
  String get companySubtitle =>
      'اكتب كود الشركة اللي وصلك من إيصال. الجهاز بيسأل عليه مرة واحدة بس.';

  @override
  String get companyContinue => 'متابعة';

  @override
  String get companyChange => 'تغيير الكود';

  @override
  String get passwordChangeTitle => 'غيّر كلمة المرور';

  @override
  String get passwordChangeSubtitle =>
      'دخلت بكلمة مرور مؤقتة. اختار كلمة مرور جديدة قبل ما تبدأ.';

  @override
  String get passwordCurrent => 'كلمة المرور المؤقتة';

  @override
  String get passwordNew => 'كلمة المرور الجديدة';

  @override
  String get passwordConfirm => 'أكّد كلمة المرور الجديدة';

  @override
  String get passwordRule => '10 حروف على الأقل، فيها حروف وأرقام';

  @override
  String get passwordMismatch => 'كلمتين المرور مش زي بعض';

  @override
  String get passwordSave => 'حفظ ومتابعة';
}
