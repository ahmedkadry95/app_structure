import 'package:app_structure/core/network/dio_error_handler.dart';
import 'package:app_structure/core/network/failures.dart';
import 'package:app_structure/core/network/network_info.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int status, Object? body, {String path = '/pos/menu'}) {
  final req = RequestOptions(path: path);
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: req, statusCode: status, data: body),
  );
}

void main() {
  test('offline wins over everything', () {
    final e = DioException(
      requestOptions: RequestOptions(),
      error: const OfflineException(),
    );
    expect(handleDioError(e), const OfflineFailure());
  });

  test('timeouts and connection errors are network failures', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    ]) {
      final e = DioException(requestOptions: RequestOptions(), type: type);
      expect(handleDioError(e), const NetworkFailure(), reason: '$type');
    }
  });

  test('401 on an API call = session expired', () {
    expect(handleDioError(_bad(401, null)), const UnauthorizedFailure());
  });

  test('401 on login keeps the server message (wrong code/user/password)', () {
    final f = handleDioError(
      _bad(401, {
        'statusCode': 401,
        'messageAr': 'بيانات غلط',
        'messageEn': 'Wrong details',
      }, path: '/auth/login'),
    );
    expect(f, isA<ServerFailure>());
    expect((f as ServerFailure).message('ar'), 'بيانات غلط');
    expect(f.message('en'), 'Wrong details');
  });

  test('401 on login without a body = invalid credentials', () {
    expect(
      handleDioError(_bad(401, null, path: '/auth/login')),
      const InvalidCredentialsFailure(),
    );
  });

  test('409 = conflict (rowVersion)', () {
    expect(handleDioError(_bad(409, null)), const ConflictFailure());
  });

  test('400 with errors keeps code and both languages', () {
    final f =
        handleDioError(
              _bad(400, {
                'status': 400,
                'errorsAr': {
                  'NoRegister': ['مفيش وردية'],
                },
                'errorsEn': {
                  'NoRegister': ['No open shift'],
                },
              }),
            )
            as ServerFailure;
    expect(f.errorCode, 'NoRegister');
    expect(f.statusCode, 400);
    expect(f.message('ar'), 'مفيش وردية');
  });

  test('message falls back to the other language', () {
    const f = ServerFailure(messageEn: 'only english');
    expect(f.message('ar'), 'only english');
    expect(const ServerFailure().message('ar'), isNull);
  });

  test('403 without a body = unauthorized; 500 = server failure', () {
    expect(handleDioError(_bad(403, null)), const UnauthorizedFailure());
    expect(
      handleDioError(_bad(500, '<html>')),
      const ServerFailure(statusCode: 500),
    );
  });
}
