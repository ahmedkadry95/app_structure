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
  /// **'اسم المستخدم أو كلمة المرور غير صحيحة'**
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

  /// No description provided for @posCurrentOrder.
  ///
  /// In ar, this message translates to:
  /// **'الطلب الحالي'**
  String get posCurrentOrder;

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
  /// **'ادفع'**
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
  /// **'الطلب اتعلّق — تقدر ترجعله من الطلبات المعلّقة'**
  String get posOrderHeld;

  /// No description provided for @posPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get posPaymentTitle;

  /// No description provided for @posCash.
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get posCash;

  /// No description provided for @posCard.
  ///
  /// In ar, this message translates to:
  /// **'كارت'**
  String get posCard;

  /// No description provided for @posReceived.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get posReceived;

  /// No description provided for @posChange.
  ///
  /// In ar, this message translates to:
  /// **'الباقي'**
  String get posChange;

  /// No description provided for @posExact.
  ///
  /// In ar, this message translates to:
  /// **'بالظبط'**
  String get posExact;

  /// No description provided for @posConfirmPayment.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الدفع'**
  String get posConfirmPayment;

  /// No description provided for @posAmountTooLow.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أقل من الإجمالي'**
  String get posAmountTooLow;

  /// No description provided for @posCardHint.
  ///
  /// In ar, this message translates to:
  /// **'مرّر الكارت على الماكينة، وبعد ما تتم أكّد هنا.'**
  String get posCardHint;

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
