import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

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

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginUsername.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get loginUsername;

  /// No description provided for @loginPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get loginPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginSubmit;

  /// No description provided for @loginUsernameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المستخدم'**
  String get loginUsernameRequired;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور'**
  String get loginPasswordRequired;

  /// ترحيب فوق بيانات الجلسة في الشاشة الرئيسية
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTitle;

  /// No description provided for @homeLogout.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get homeLogout;

  /// No description provided for @homeCompany.
  ///
  /// In ar, this message translates to:
  /// **'الشركة'**
  String get homeCompany;

  /// No description provided for @homeBranch.
  ///
  /// In ar, this message translates to:
  /// **'الفرع'**
  String get homeBranch;

  /// No description provided for @homeCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get homeCurrency;

  /// No description provided for @homeSessionId.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجلسة'**
  String get homeSessionId;

  /// No description provided for @commonRetry.
  ///
  /// In ar, this message translates to:
  /// **'حاول تاني'**
  String get commonRetry;

  /// No description provided for @commonOffline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت'**
  String get commonOffline;

  /// No description provided for @errorOffline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت، اتأكد من الشبكة'**
  String get errorOffline;

  /// No description provided for @errorNetwork.
  ///
  /// In ar, this message translates to:
  /// **'في مشكلة في الاتصال بالسيرفر'**
  String get errorNetwork;

  /// No description provided for @errorSessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة، سجّل دخول تاني'**
  String get errorSessionExpired;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'كود الشركة أو اسم المستخدم أو كلمة المرور غير صحيحة'**
  String get errorInvalidCredentials;

  /// No description provided for @errorServer.
  ///
  /// In ar, this message translates to:
  /// **'حصل خطأ من السيرفر'**
  String get errorServer;

  /// No description provided for @errorUnexpected.
  ///
  /// In ar, this message translates to:
  /// **'حصل خطأ غير متوقع'**
  String get errorUnexpected;

  /// No description provided for @test.
  ///
  /// In ar, this message translates to:
  /// **'تجريبي'**
  String get test;

  /// No description provided for @themeDay.
  ///
  /// In ar, this message translates to:
  /// **'نهار هادي'**
  String get themeDay;

  /// No description provided for @themeNight.
  ///
  /// In ar, this message translates to:
  /// **'ليل هادي'**
  String get themeNight;

  /// No description provided for @posOrderEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الطلب فاضي'**
  String get posOrderEmpty;

  /// No description provided for @posOrderEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'دوس على أي صنف من المنيو عشان يتضاف'**
  String get posOrderEmptyHint;

  /// No description provided for @posItemCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش أصناف} =1{صنف واحد} =2{صنفين} few{{count} أصناف} other{{count} صنف}}'**
  String posItemCount(int count);

  /// No description provided for @posSubtotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي الفرعي'**
  String get posSubtotal;

  /// No description provided for @posService.
  ///
  /// In ar, this message translates to:
  /// **'خدمة {percent}٪'**
  String posService(int percent);

  /// No description provided for @posVat.
  ///
  /// In ar, this message translates to:
  /// **'ضريبة القيمة المضافة {percent}٪'**
  String posVat(int percent);

  /// No description provided for @posTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get posTotal;

  /// No description provided for @posPay.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get posPay;

  /// No description provided for @posHold.
  ///
  /// In ar, this message translates to:
  /// **'تعليق'**
  String get posHold;

  /// No description provided for @posClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get posClear;

  /// No description provided for @posClearConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'نمسح الطلب؟'**
  String get posClearConfirmTitle;

  /// No description provided for @posClearConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'كل الأصناف هتتشال من الطلب الحالي.'**
  String get posClearConfirmBody;

  /// No description provided for @posCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get posCancel;

  /// No description provided for @posHeldOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المعلّقة'**
  String get posHeldOrders;

  /// No description provided for @posHeldEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلبات معلّقة'**
  String get posHeldEmpty;

  /// No description provided for @posResume.
  ///
  /// In ar, this message translates to:
  /// **'كمّل الطلب'**
  String get posResume;

  /// No description provided for @posDiscard.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get posDiscard;

  /// No description provided for @posOrderHeld.
  ///
  /// In ar, this message translates to:
  /// **'الطلب اتعلّق — تلاقيه في تبويب الطلبات'**
  String get posOrderHeld;

  /// No description provided for @posPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get posPaymentTitle;

  /// No description provided for @posChange.
  ///
  /// In ar, this message translates to:
  /// **'الباقي'**
  String get posChange;

  /// No description provided for @posPaidMessage.
  ///
  /// In ar, this message translates to:
  /// **'اتدفع طلب رقم {number}'**
  String posPaidMessage(String number);

  /// No description provided for @posPaidWithChange.
  ///
  /// In ar, this message translates to:
  /// **'اتدفع طلب رقم {number} — الباقي {change}'**
  String posPaidWithChange(String number, String change);

  /// No description provided for @posCurrency.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get posCurrency;

  /// No description provided for @posMenuEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أصناف في القسم ده'**
  String get posMenuEmpty;

  /// No description provided for @posMenuError.
  ///
  /// In ar, this message translates to:
  /// **'مقدرناش نحمّل المنيو'**
  String get posMenuError;

  /// No description provided for @navMenu.
  ///
  /// In ar, this message translates to:
  /// **'القائمة'**
  String get navMenu;

  /// No description provided for @navPos.
  ///
  /// In ar, this message translates to:
  /// **'نقطة البيع'**
  String get navPos;

  /// No description provided for @navTables.
  ///
  /// In ar, this message translates to:
  /// **'الطاولات'**
  String get navTables;

  /// No description provided for @navOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get navOrders;

  /// No description provided for @navAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get navAppearance;

  /// No description provided for @navLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get navLanguage;

  /// No description provided for @posSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الصنف أو الكود'**
  String get posSearchHint;

  /// No description provided for @posCategories.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get posCategories;

  /// No description provided for @posSearchResults.
  ///
  /// In ar, this message translates to:
  /// **'نتايج البحث ({count})'**
  String posSearchResults(int count);

  /// No description provided for @posNewOrder.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get posNewOrder;

  /// No description provided for @posChooseType.
  ///
  /// In ar, this message translates to:
  /// **'اختار نوع الطلب عشان نبدأ'**
  String get posChooseType;

  /// No description provided for @posTypeTakeaway.
  ///
  /// In ar, this message translates to:
  /// **'تيك أواي'**
  String get posTypeTakeaway;

  /// No description provided for @posTypeDineIn.
  ///
  /// In ar, this message translates to:
  /// **'صالة'**
  String get posTypeDineIn;

  /// No description provided for @posTypeDelivery.
  ///
  /// In ar, this message translates to:
  /// **'توصيل'**
  String get posTypeDelivery;

  /// No description provided for @posTypeTakeawayHint.
  ///
  /// In ar, this message translates to:
  /// **'الزبون هياخد الطلب معاه'**
  String get posTypeTakeawayHint;

  /// No description provided for @posTypeDineInHint.
  ///
  /// In ar, this message translates to:
  /// **'على ترابيزة في المكان — عليه خدمة'**
  String get posTypeDineInHint;

  /// No description provided for @posTypeDeliveryHint.
  ///
  /// In ar, this message translates to:
  /// **'يتوصّل لعنوان العميل'**
  String get posTypeDeliveryHint;

  /// No description provided for @posOrderNumber.
  ///
  /// In ar, this message translates to:
  /// **'طلب ⁦#{number}⁩'**
  String posOrderNumber(String number);

  /// No description provided for @posCustomerSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث عميل'**
  String get posCustomerSearch;

  /// No description provided for @posAddCustomer.
  ///
  /// In ar, this message translates to:
  /// **'عميل جديد'**
  String get posAddCustomer;

  /// No description provided for @posRemoveCustomer.
  ///
  /// In ar, this message translates to:
  /// **'شيل العميل'**
  String get posRemoveCustomer;

  /// No description provided for @posPayAmount.
  ///
  /// In ar, this message translates to:
  /// **'الدفع · {amount}'**
  String posPayAmount(String amount);

  /// No description provided for @posBasePrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر الأساسي'**
  String get posBasePrice;

  /// No description provided for @posQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get posQuantity;

  /// No description provided for @posNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات التحضير'**
  String get posNotes;

  /// No description provided for @posNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: من غير بصل، سكر خفيف'**
  String get posNotesHint;

  /// No description provided for @posSaveWithPrice.
  ///
  /// In ar, this message translates to:
  /// **'حفظ · {price}'**
  String posSaveWithPrice(String price);

  /// No description provided for @posDeleteItem.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصنف'**
  String get posDeleteItem;

  /// No description provided for @posClose.
  ///
  /// In ar, this message translates to:
  /// **'قفل'**
  String get posClose;

  /// No description provided for @posCustomerSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم العميل أو رقم الموبايل'**
  String get posCustomerSearchHint;

  /// No description provided for @posNoCustomers.
  ///
  /// In ar, this message translates to:
  /// **'مفيش عملاء بالبحث ده'**
  String get posNoCustomers;

  /// No description provided for @posCustomerFullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكامل'**
  String get posCustomerFullName;

  /// No description provided for @posCustomerPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get posCustomerPhone;

  /// No description provided for @posCustomerBirthday.
  ///
  /// In ar, this message translates to:
  /// **'عيد الميلاد'**
  String get posCustomerBirthday;

  /// No description provided for @posCustomerAnniversary.
  ///
  /// In ar, this message translates to:
  /// **'ذكرى سنوية'**
  String get posCustomerAnniversary;

  /// No description provided for @posCustomerAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get posCustomerAddress;

  /// No description provided for @posCustomerNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get posCustomerNotes;

  /// No description provided for @posOptional.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get posOptional;

  /// No description provided for @posStepOf.
  ///
  /// In ar, this message translates to:
  /// **'خطوة {step} من {total}'**
  String posStepOf(int step, int total);

  /// No description provided for @posNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get posNext;

  /// No description provided for @posBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get posBack;

  /// No description provided for @posSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get posSave;

  /// No description provided for @posNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم العميل'**
  String get posNameRequired;

  /// No description provided for @posPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل لازم يبقى 10 أرقام ويبدأ بـ 1'**
  String get posPhoneInvalid;

  /// No description provided for @posPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get posPaid;

  /// No description provided for @posRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get posRemaining;

  /// No description provided for @posPaymentMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get posPaymentMethod;

  /// No description provided for @posAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get posAmount;

  /// No description provided for @posFullAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ كله'**
  String get posFullAmount;

  /// No description provided for @posAddPayment.
  ///
  /// In ar, this message translates to:
  /// **'إضافة {amount} · {method}'**
  String posAddPayment(String amount, String method);

  /// No description provided for @posPayments.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات'**
  String get posPayments;

  /// No description provided for @posNoPayments.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش دفعات'**
  String get posNoPayments;

  /// No description provided for @posBackToOrder.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للطلب'**
  String get posBackToOrder;

  /// No description provided for @posCompleteOrder.
  ///
  /// In ar, this message translates to:
  /// **'قفل الطلب'**
  String get posCompleteOrder;

  /// No description provided for @posRemainingAmount.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي {amount}'**
  String posRemainingAmount(String amount);

  /// No description provided for @posChangeDue.
  ///
  /// In ar, this message translates to:
  /// **'الباقي للزبون {amount}'**
  String posChangeDue(String amount);

  /// No description provided for @posOverpayNonCash.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من المتبقي — الكاش بس اللي بيرجّع باقي'**
  String get posOverpayNonCash;

  /// No description provided for @posOrderSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الطلب'**
  String get posOrderSummary;

  /// No description provided for @posCompletedOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المدفوعة'**
  String get posCompletedOrders;

  /// No description provided for @posNoCompleted.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش طلبات اتدفعت في الوردية دي'**
  String get posNoCompleted;

  /// No description provided for @posNoOrders.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلبات لسه'**
  String get posNoOrders;

  /// No description provided for @posNoOrdersHint.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المعلّقة والمدفوعة هتظهر هنا'**
  String get posNoOrdersHint;

  /// No description provided for @loginWelcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك عشان تبدأ الوردية'**
  String get loginSubtitle;

  /// No description provided for @loginTagline.
  ///
  /// In ar, this message translates to:
  /// **'نقطة بيع هادية وسريعة لمطعمك'**
  String get loginTagline;

  /// No description provided for @loginFeatureMenu.
  ///
  /// In ar, this message translates to:
  /// **'منيو بالأقسام والإضافات'**
  String get loginFeatureMenu;

  /// No description provided for @loginFeaturePayments.
  ///
  /// In ar, this message translates to:
  /// **'دفع مقسّم على كذا طريقة'**
  String get loginFeaturePayments;

  /// No description provided for @loginFeatureCustomers.
  ///
  /// In ar, this message translates to:
  /// **'عملاء وعناوين للتوصيل'**
  String get loginFeatureCustomers;

  /// No description provided for @loginCompany.
  ///
  /// In ar, this message translates to:
  /// **'كود الشركة'**
  String get loginCompany;

  /// No description provided for @loginCompanyRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود الشركة'**
  String get loginCompanyRequired;

  /// No description provided for @errorConflict.
  ///
  /// In ar, this message translates to:
  /// **'حد تاني عدّل نفس الطلب — حمّله تاني'**
  String get errorConflict;

  /// No description provided for @posCardNetwork.
  ///
  /// In ar, this message translates to:
  /// **'شبكة الكارت'**
  String get posCardNetwork;

  /// No description provided for @posReference.
  ///
  /// In ar, this message translates to:
  /// **'رقم العملية'**
  String get posReference;

  /// No description provided for @posTableNumber.
  ///
  /// In ar, this message translates to:
  /// **'ترابيزة ⁦{number}⁩'**
  String posTableNumber(String number);

  /// No description provided for @posPickTable.
  ///
  /// In ar, this message translates to:
  /// **'اختار ترابيزة'**
  String get posPickTable;

  /// No description provided for @posChooseTable.
  ///
  /// In ar, this message translates to:
  /// **'اختار الترابيزة'**
  String get posChooseTable;

  /// No description provided for @posRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get posRefresh;

  /// No description provided for @posNoTables.
  ///
  /// In ar, this message translates to:
  /// **'مفيش ترابيزات متسجلة للفرع ده'**
  String get posNoTables;

  /// No description provided for @posTableFree.
  ///
  /// In ar, this message translates to:
  /// **'فاضية'**
  String get posTableFree;

  /// No description provided for @posTableBusy.
  ///
  /// In ar, this message translates to:
  /// **'مشغولة'**
  String get posTableBusy;

  /// No description provided for @posTableReserved.
  ///
  /// In ar, this message translates to:
  /// **'محجوزة'**
  String get posTableReserved;

  /// No description provided for @posTableBlocked.
  ///
  /// In ar, this message translates to:
  /// **'مقفولة'**
  String get posTableBlocked;

  /// No description provided for @posServiceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get posServiceLabel;

  /// No description provided for @posVatLabel.
  ///
  /// In ar, this message translates to:
  /// **'الضريبة'**
  String get posVatLabel;

  /// No description provided for @posDeliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get posDeliveryFee;

  /// No description provided for @posTaxAtPayment.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة والضريبة بتتحسب عند الدفع'**
  String get posTaxAtPayment;

  /// No description provided for @posNeedsCustomer.
  ///
  /// In ar, this message translates to:
  /// **'الدليفري محتاج عميل بعنوان — اختار العميل الأول'**
  String get posNeedsCustomer;

  /// No description provided for @posRetryHint.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد إن السيرفر شغال وجرّب تاني'**
  String get posRetryHint;

  /// No description provided for @shiftOpenTitle.
  ///
  /// In ar, this message translates to:
  /// **'افتح الوردية'**
  String get shiftOpenTitle;

  /// No description provided for @shiftOpenHint.
  ///
  /// In ar, this message translates to:
  /// **'مفيش وردية مفتوحة على الفرع. اختار الجهاز واكتب العهدة اللي في الدرج.'**
  String get shiftOpenHint;

  /// No description provided for @shiftTerminal.
  ///
  /// In ar, this message translates to:
  /// **'الجهاز'**
  String get shiftTerminal;

  /// No description provided for @shiftNoTerminals.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أجهزة كاشير متسجلة للفرع'**
  String get shiftNoTerminals;

  /// No description provided for @shiftOpeningFloat.
  ///
  /// In ar, this message translates to:
  /// **'العهدة (جنيه)'**
  String get shiftOpeningFloat;

  /// No description provided for @shiftOpeningFloatHint.
  ///
  /// In ar, this message translates to:
  /// **'الفلوس اللي في الدرج أول الوردية'**
  String get shiftOpeningFloatHint;

  /// No description provided for @shiftNoPermission.
  ///
  /// In ar, this message translates to:
  /// **'حسابك مش مسموح له يفتح وردية — كلّم المدير'**
  String get shiftNoPermission;

  /// No description provided for @shiftOpenAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح الوردية'**
  String get shiftOpenAction;

  /// No description provided for @companyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل كود الشركة'**
  String get companyTitle;

  /// No description provided for @companySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كود الشركة اللي وصلك من إيصال. الجهاز بيسأل عليه مرة واحدة بس.'**
  String get companySubtitle;

  /// No description provided for @companyContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get companyContinue;

  /// No description provided for @companyChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الكود'**
  String get companyChange;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In ar, this message translates to:
  /// **'غيّر كلمة المرور'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'دخلت بكلمة مرور مؤقتة. اختار كلمة مرور جديدة قبل ما تبدأ.'**
  String get passwordChangeSubtitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور المؤقتة'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أكّد كلمة المرور الجديدة'**
  String get passwordConfirm;

  /// No description provided for @passwordRule.
  ///
  /// In ar, this message translates to:
  /// **'10 حروف على الأقل، فيها حروف وأرقام'**
  String get passwordRule;

  /// No description provided for @passwordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتين المرور مش زي بعض'**
  String get passwordMismatch;

  /// No description provided for @passwordSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ ومتابعة'**
  String get passwordSave;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppL10nAr();
    case 'en':
      return AppL10nEn();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
