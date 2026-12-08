import 'app_env.dart';

class AppConfig {
  const AppConfig._();

  static String get baseUrl => AppEnv.current.baseUrl;

  /// `--dart-define=USE_MOCK=true`: بيانات وهمية من غير سيرفر (للعرض
  /// والتجارب). من غيره التطبيق بيكلم RestaurantSystem2.
  static const bool useMock = bool.fromEnvironment('USE_MOCK');

  /// مع السيرفر الحقيقي لازم دخول. مع البيانات الوهمية ممكن ترجّعه بـ
  /// `--dart-define=REQUIRE_LOGIN=true`.
  static const bool requireLogin =
      !useMock || bool.fromEnvironment('REQUIRE_LOGIN');
}
