// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginUsername => 'Username';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginUsernameRequired => 'Enter your username';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String homeGreeting(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homeTitle => 'Home';

  @override
  String get homeLogout => 'Sign out';

  @override
  String get homeCompany => 'Company';

  @override
  String get homeBranch => 'Branch';

  @override
  String get homeCurrency => 'Currency';

  @override
  String get homeSessionId => 'Session ID';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonOffline => 'No internet connection';

  @override
  String get errorOffline => 'No internet connection — check your network';

  @override
  String get errorNetwork => 'Could not reach the server';

  @override
  String get errorSessionExpired =>
      'Your session expired, please sign in again';

  @override
  String get errorInvalidCredentials => 'Incorrect username or password';

  @override
  String get errorServer => 'The server returned an error';

  @override
  String get errorUnexpected => 'Something went wrong';

  @override
  String get test => 'TEST';

  @override
  String get themeDay => 'Calm Day';

  @override
  String get themeNight => 'Calm Night';

  @override
  String get posCurrentOrder => 'Current order';

  @override
  String get posOrderEmpty => 'No items yet';

  @override
  String get posOrderEmptyHint => 'Tap an item on the menu to add it';

  @override
  String posItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String posService(int percent) {
    return 'Service $percent%';
  }

  @override
  String posVat(int percent) {
    return 'VAT $percent%';
  }

  @override
  String get posTotal => 'Total';

  @override
  String get posPay => 'Pay';

  @override
  String get posHold => 'Hold';

  @override
  String get posClear => 'Clear';

  @override
  String get posClearConfirmTitle => 'Clear this order?';

  @override
  String get posClearConfirmBody =>
      'All items will be removed from the current order.';

  @override
  String get posCancel => 'Cancel';

  @override
  String get posHeldOrders => 'Held orders';

  @override
  String get posHeldEmpty => 'No held orders';

  @override
  String get posResume => 'Resume';

  @override
  String get posDiscard => 'Discard';

  @override
  String get posOrderHeld => 'Order held — resume it from Held orders';

  @override
  String get posPaymentTitle => 'Payment';

  @override
  String get posCash => 'Cash';

  @override
  String get posCard => 'Card';

  @override
  String get posReceived => 'Amount received';

  @override
  String get posChange => 'Change';

  @override
  String get posExact => 'Exact';

  @override
  String get posConfirmPayment => 'Confirm payment';

  @override
  String get posAmountTooLow => 'Amount is less than the total';

  @override
  String get posCardHint => 'Run the card on the terminal, then confirm here.';

  @override
  String posPaidMessage(String number) {
    return 'Order #$number paid';
  }

  @override
  String posPaidWithChange(String number, String change) {
    return 'Order #$number paid — change $change';
  }

  @override
  String get posCurrency => 'EGP';

  @override
  String get posMenuEmpty => 'No items in this category';

  @override
  String get posMenuError => 'Couldn\'t load the menu';
}
