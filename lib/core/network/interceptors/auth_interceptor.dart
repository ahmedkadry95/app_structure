import 'package:dio/dio.dart';

import '../token_store.dart';

/// بيحط `Authorization: Bearer` على كل ريكوست ما عدا اللوجين والتجديد.
class AuthInterceptor extends Interceptor {
  final TokenStore tokenStore;

  AuthInterceptor(this.tokenStore);

  static bool isAuthCall(String path) =>
      path.endsWith('/auth/login') || path.endsWith('/auth/refresh');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenStore.token;
    if (token != null && !isAuthCall(options.path)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
