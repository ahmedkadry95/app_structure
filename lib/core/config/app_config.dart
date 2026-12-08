import 'app_env.dart';

class AppConfig {
  const AppConfig._();

  static String get baseUrl => AppEnv.current.baseUrl;

  static const String workstation = String.fromEnvironment(
    'WORKSTATION',
    defaultValue: 'webclient',
  );

  /// الكاشير بيشتغل من غير لوجين لحد ما نقرر شكل الدخول على الـ iPad.
  /// `--dart-define=REQUIRE_LOGIN=true` بيرجّع شاشة اللوجين.
  static const bool requireLogin = bool.fromEnvironment('REQUIRE_LOGIN');
}
