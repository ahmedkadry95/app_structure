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
  String get errorInvalidCredentials =>
      'Incorrect company code, username or password';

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
  String get posOrderHeld => 'Order held — find it in the Orders tab';

  @override
  String get posPaymentTitle => 'Payment';

  @override
  String get posChange => 'Change';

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

  @override
  String get navMenu => 'Menu';

  @override
  String get navPos => 'POS';

  @override
  String get navTables => 'Tables';

  @override
  String get navOrders => 'Orders';

  @override
  String get navAppearance => 'Appearance';

  @override
  String get navLanguage => 'Language';

  @override
  String get posSearchHint => 'Search by item name or code';

  @override
  String get posCategories => 'Categories';

  @override
  String posSearchResults(int count) {
    return 'Search results ($count)';
  }

  @override
  String get posNewOrder => 'New order';

  @override
  String get posChooseType => 'Choose the order type to start';

  @override
  String get posTypeTakeaway => 'Takeaway';

  @override
  String get posTypeDineIn => 'Dine-in';

  @override
  String get posTypeDelivery => 'Delivery';

  @override
  String get posTypeTakeawayHint => 'The customer takes the order away';

  @override
  String get posTypeDineInHint => 'At a table — service charge applies';

  @override
  String get posTypeDeliveryHint => 'Delivered to the customer\'s address';

  @override
  String posOrderNumber(String number) {
    return 'Order ⁦#$number⁩';
  }

  @override
  String get posCustomerSearch => 'Find customer';

  @override
  String get posAddCustomer => 'New customer';

  @override
  String get posRemoveCustomer => 'Remove customer';

  @override
  String posPayAmount(String amount) {
    return 'Pay · $amount';
  }

  @override
  String get posBasePrice => 'Base price';

  @override
  String get posQuantity => 'Quantity';

  @override
  String get posNotes => 'Preparation notes';

  @override
  String get posNotesHint => 'e.g. no onions, light sugar';

  @override
  String posSaveWithPrice(String price) {
    return 'Save · $price';
  }

  @override
  String get posDeleteItem => 'Remove item';

  @override
  String get posClose => 'Close';

  @override
  String get posCustomerSearchHint => 'Customer name or mobile number';

  @override
  String get posNoCustomers => 'No matching customers';

  @override
  String get posCustomerFullName => 'Full name';

  @override
  String get posCustomerPhone => 'Mobile number';

  @override
  String get posCustomerBirthday => 'Birthday';

  @override
  String get posCustomerAnniversary => 'Anniversary';

  @override
  String get posCustomerAddress => 'Address';

  @override
  String get posCustomerNotes => 'Notes';

  @override
  String get posOptional => 'optional';

  @override
  String posStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get posNext => 'Next';

  @override
  String get posBack => 'Back';

  @override
  String get posSave => 'Save';

  @override
  String get posNameRequired => 'Enter the customer\'s name';

  @override
  String get posPhoneInvalid => 'Mobile must be 10 digits starting with 1';

  @override
  String get posPaid => 'Paid';

  @override
  String get posRemaining => 'Remaining';

  @override
  String get posPaymentMethod => 'Payment method';

  @override
  String get posAmount => 'Amount';

  @override
  String get posFullAmount => 'Full amount';

  @override
  String posAddPayment(String amount, String method) {
    return 'Add $amount · $method';
  }

  @override
  String get posPayments => 'Payments';

  @override
  String get posNoPayments => 'No payments yet';

  @override
  String get posBackToOrder => 'Back to order';

  @override
  String get posCompleteOrder => 'Complete order';

  @override
  String posRemainingAmount(String amount) {
    return 'Remaining $amount';
  }

  @override
  String posChangeDue(String amount) {
    return 'Change due $amount';
  }

  @override
  String get posOverpayNonCash =>
      'More than the remaining amount — only cash gives change';

  @override
  String get posOrderSummary => 'Order summary';

  @override
  String get posCompletedOrders => 'Paid orders';

  @override
  String get posNoCompleted => 'No paid orders this shift yet';

  @override
  String get posNoOrders => 'No orders yet';

  @override
  String get posNoOrdersHint => 'Held and paid orders will show here';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to start your shift';

  @override
  String get loginTagline => 'A calm, fast point of sale for your restaurant';

  @override
  String get loginFeatureMenu => 'Menu with categories and modifiers';

  @override
  String get loginFeaturePayments => 'Split payments across tenders';

  @override
  String get loginFeatureCustomers => 'Customers and delivery addresses';

  @override
  String get loginCompany => 'Company code';

  @override
  String get loginCompanyRequired => 'Enter the company code';

  @override
  String get errorConflict => 'Someone else changed this order — reload it';

  @override
  String get posCardNetwork => 'Card network';

  @override
  String get posReference => 'Reference number';

  @override
  String posTableNumber(String number) {
    return 'Table ⁦$number⁩';
  }

  @override
  String get posPickTable => 'Pick a table';

  @override
  String get posChooseTable => 'Choose a table';

  @override
  String get posRefresh => 'Refresh';

  @override
  String get posNoTables => 'No tables are set up for this branch';

  @override
  String get posTableFree => 'Free';

  @override
  String get posTableBusy => 'Occupied';

  @override
  String get posTableReserved => 'Reserved';

  @override
  String get posTableBlocked => 'Unavailable';

  @override
  String get posServiceLabel => 'Service';

  @override
  String get posVatLabel => 'VAT';

  @override
  String get posDeliveryFee => 'Delivery fee';

  @override
  String get posTaxAtPayment => 'Service and VAT are added at payment';

  @override
  String get posNeedsCustomer =>
      'Delivery needs a customer with an address — pick one first';

  @override
  String get posRetryHint => 'Check the server is running and try again';

  @override
  String get shiftOpenTitle => 'Open the shift';

  @override
  String get shiftOpenHint =>
      'No shift is open on this branch. Pick the till and enter the cash in the drawer.';

  @override
  String get shiftTerminal => 'Till';

  @override
  String get shiftNoTerminals => 'No tills are set up for this branch';

  @override
  String get shiftOpeningFloat => 'Opening float (EGP)';

  @override
  String get shiftOpeningFloatHint => 'Cash in the drawer at the start';

  @override
  String get shiftNoPermission =>
      'Your account can\'t open a shift — ask a manager';

  @override
  String get shiftOpenAction => 'Open shift';

  @override
  String get companyTitle => 'Enter your company code';

  @override
  String get companySubtitle =>
      'Type the company code you got from Eesal. This device asks for it only once.';

  @override
  String get companyContinue => 'Continue';

  @override
  String get companyChange => 'Change code';

  @override
  String get passwordChangeTitle => 'Change your password';

  @override
  String get passwordChangeSubtitle =>
      'You signed in with a temporary password. Choose a new one before you start.';

  @override
  String get passwordCurrent => 'Temporary password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordConfirm => 'Confirm the new password';

  @override
  String get passwordRule => 'At least 10 characters, with letters and digits';

  @override
  String get passwordMismatch => 'The passwords do not match';

  @override
  String get passwordSave => 'Save and continue';
}
