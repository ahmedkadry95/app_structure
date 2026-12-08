import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../logging/app_logger.dart';
import '../logging/interceptors/redacted_dio_logger.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/connectivity_interceptor.dart';
import 'interceptors/token_refresh_interceptor.dart';
import 'network_info.dart';
import 'token_store.dart';

class ApiClient {
  final Dio dio;

  ApiClient({
    required TokenStore tokenStore,
    required NetworkInfo networkInfo,
    required AppLogger logger,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: AppConfig.baseUrl,
           connectTimeout: const Duration(seconds: 20),
           receiveTimeout: const Duration(seconds: 20),
           contentType: Headers.jsonContentType,
           headers: {'Accept': 'application/json'},
         ),
       ) {
    dio.interceptors.add(ConnectivityInterceptor(networkInfo));
    dio.interceptors.add(AuthInterceptor(tokenStore));
    dio.interceptors.add(
      TokenRefreshInterceptor(tokenStore: tokenStore, dio: dio),
    );
    dio.interceptors.addAll(buildNetworkLoggers(logger));
  }
}
