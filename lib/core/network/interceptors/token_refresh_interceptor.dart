import 'package:dio/dio.dart';

import '../api_error.dart';
import '../token_store.dart';
import 'auth_interceptor.dart';

/// لما السيرفر يرد 401: بيجدد التوكن مرة واحدة ويعيد الريكوست.
/// لو التجديد فشل، بيمسح الجلسة (الراوتر بيرجع لشاشة الدخول).
///
/// Queued عشان لو كذا ريكوست رجعوا 401 مع بعض، يتجدد مرة واحدة بس.
class TokenRefreshInterceptor extends QueuedInterceptor {
  final TokenStore tokenStore;
  final Dio dio;

  /// Dio منفصل للتجديد وإعادة الريكوست عشان مايعديش على نفس الـ interceptors.
  final Dio refreshDio;

  TokenRefreshInterceptor({
    required this.tokenStore,
    required this.dio,
    Dio? refreshDio,
  }) : refreshDio = refreshDio ?? Dio(dio.options.copyWith());

  static const _retriedKey = 'token_refresh_retried';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    if (!isUnauthorized ||
        AuthInterceptor.isAuthCall(options.path) ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final sentToken = options.headers['Authorization'];
    final current = tokenStore.token;
    // ريكوست تاني جدّد التوكن وإحنا مستنيين — نعيد بالجديد على طول.
    if (current != null && sentToken != 'Bearer $current') {
      return _retry(options, handler, err);
    }

    final refreshToken = tokenStore.refreshToken;
    if (refreshToken == null) {
      await tokenStore.clear();
      return handler.next(err);
    }

    try {
      final res = await refreshDio.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = unwrapData(res.data) as Map;
      await tokenStore.save(
        token: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        mustChangePassword: data['mustChangePassword'] == true,
      );
    } catch (_) {
      await tokenStore.clear();
      return handler.next(err);
    }
    return _retry(options, handler, err);
  }

  Future<void> _retry(
    RequestOptions options,
    ErrorInterceptorHandler handler,
    DioException original,
  ) async {
    options.extra[_retriedKey] = true;
    options.headers['Authorization'] = 'Bearer ${tokenStore.token}';
    try {
      // بالـ refreshDio مش بالـ dio: الإعادة لو رجعت 401 كانت هتستنى في
      // نفس الطابور اللي إحنا شاغلينه دلوقتي (deadlock).
      handler.resolve(await refreshDio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(original);
    }
  }
}
