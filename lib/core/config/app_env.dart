import 'package:flutter/services.dart';

enum AppEnv {
  /// RestaurantSystem2 شغال على الماك (`api-http` على 5105) — الـ Simulator
  /// بيوصل للـ localhost بتاع الماك على طول.
  /// على iPad حقيقي: `--dart-define=API_URL=http://<ip-الماك>:5105/api/v1`.
  staging(
    baseUrl: String.fromEnvironment(
      'API_URL',
      defaultValue: 'http://localhost:5105/api/v1',
    ),
    showDevTools: true,
    banner: 'تجريبي',
  ),
  // TODO(api): عنوان سيرفر الإنتاج لسه ما اتحددش.
  production(
    baseUrl: String.fromEnvironment(
      'API_URL',
      defaultValue: 'https://api.eesal.app/api/v1',
    ),
    showDevTools: false,
    banner: null,
  );

  const AppEnv({
    required this.baseUrl,
    required this.showDevTools,
    required this.banner,
  });

  final String baseUrl;

  final bool showDevTools;

  final String? banner;

  bool get isStaging => this == AppEnv.staging;

  bool get isProduction => this == AppEnv.production;

  static final AppEnv current = switch (appFlavor) {
    'staging' => AppEnv.staging,
    'production' => AppEnv.production,
    _ => _missingFlavor(),
  };

  static AppEnv _missingFlavor() {
    assert(
      false,
      'التطبيق اتبنى من غير --flavor.\n'
      'شغّله بـ: flutter run --flavor staging',
    );
    return AppEnv.production;
  }
}
