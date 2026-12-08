import 'package:dio/dio.dart';

import 'api_error.dart';
import 'failures.dart';
import 'network_info.dart';

Failure handleDioError(DioException e) {
  if (e.error is OfflineException) return const OfflineFailure();

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();

    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final error = ApiError.tryParse(e.response?.data);
      final isLogin = e.requestOptions.path.endsWith('/auth/login');

      // 401 على اللوجين = بيانات غلط، مش جلسة منتهية.
      if (statusCode == 401 && !isLogin) return const UnauthorizedFailure();
      if (statusCode == 409) return const ConflictFailure();

      if (error != null && error.hasMessage) {
        return ServerFailure(
          messageAr: error.messageAr,
          messageEn: error.messageEn,
          errorCode: error.code,
          statusCode: statusCode,
        );
      }

      return switch (statusCode) {
        401 => const InvalidCredentialsFailure(),
        403 => const UnauthorizedFailure(),
        _ => ServerFailure(statusCode: statusCode),
      };

    default:
      return const NetworkFailure();
  }
}
