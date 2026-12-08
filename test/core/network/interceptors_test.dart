import 'dart:convert';
import 'dart:typed_data';

import 'package:app_structure/core/network/interceptors/auth_interceptor.dart';
import 'package:app_structure/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:app_structure/core/network/token_store.dart';
import 'package:app_structure/core/storage/secure_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// سيرفر وهمي: بيسجّل الريكوستات ويرد من [handler].
class _FakeServer implements HttpClientAdapter {
  _FakeServer(this.handler);

  final (int, Object?) Function(RequestOptions o) handler;
  final List<RequestOptions> calls = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// الريكوستات اللي وصلت لجزء معيّن من السيرفر.
class _Calls {
  final List<RequestOptions> calls = [];

  void add(RequestOptions o) => calls.add(o);
}

void main() {
  late TokenStore tokens;

  setUp(() async {
    tokens = TokenStore(InMemorySecureStore());
    await tokens.save(token: 'old', refreshToken: 'r-old');
  });

  /// بيبني dio بنفس ترتيب ApiClient: Auth ثم Refresh.
  /// سيرفر واحد للاتنين (زي الحقيقة)، و`/auth/refresh` ليه رد لوحده.
  (Dio, _Calls, _Calls) build(
    (int, Object?) Function(RequestOptions o) api, {
    (int, Object?) Function(RequestOptions o)? refresh,
  }) {
    final apiCalls = _Calls();
    final refreshCalls = _Calls();
    final server = _FakeServer((o) {
      if (o.path.endsWith('/auth/refresh')) {
        refreshCalls.add(o);
        return refresh?.call(o) ??
            (
              200,
              {
                'status': 200,
                'data': {'accessToken': 'new', 'refreshToken': 'r-new'},
              },
            );
      }
      apiCalls.add(o);
      return api(o);
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://x/api/v1'))
      ..httpClientAdapter = server;
    final refreshDio = Dio(BaseOptions(baseUrl: 'http://x/api/v1'))
      ..httpClientAdapter = server;
    dio.interceptors
      ..add(AuthInterceptor(tokens))
      ..add(
        TokenRefreshInterceptor(
          tokenStore: tokens,
          dio: dio,
          refreshDio: refreshDio,
        ),
      );
    return (dio, apiCalls, refreshCalls);
  }

  test('adds the Bearer header to API calls but not to login', () async {
    final (dio, server, _) = build((_) => (200, {'data': 1}));
    await dio.get<dynamic>('/pos/menu');
    await dio.post<dynamic>('/auth/login', data: {});
    expect(server.calls[0].headers['Authorization'], 'Bearer old');
    expect(server.calls[1].headers['Authorization'], isNull);
  });

  test('401 → refreshes once, saves the new tokens and retries', () async {
    final (dio, server, refreshServer) = build(
      (o) => o.headers['Authorization'] == 'Bearer new'
          ? (200, {'data': 'ok'})
          : (401, {'statusCode': 401}),
    );
    final res = await dio.get<dynamic>('/pos/menu');
    expect(res.data, {'data': 'ok'});
    expect(server.calls, hasLength(2));
    expect(refreshServer.calls.single.data, {'refreshToken': 'r-old'});
    expect(tokens.token, 'new');
    expect(tokens.refreshToken, 'r-new');
  });

  test('refresh refused → session cleared and the 401 goes through', () async {
    final (dio, _, _) = build(
      (_) => (401, {'statusCode': 401}),
      refresh: (_) => (401, {'statusCode': 401}),
    );
    await expectLater(
      dio.get<dynamic>('/pos/menu'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(tokens.isLoggedIn, isFalse);
  });

  test('still 401 after the retry → no refresh loop', () async {
    final (dio, server, refreshServer) = build(
      (_) => (401, {'statusCode': 401}),
    );
    await expectLater(
      dio.get<dynamic>('/pos/menu'),
      throwsA(isA<DioException>()),
    );
    expect(refreshServer.calls, hasLength(1));
    expect(server.calls, hasLength(2));
  });

  test('a 401 on login is not refreshed', () async {
    final (dio, _, refreshServer) = build((_) => (401, {'statusCode': 401}));
    await expectLater(
      dio.post<dynamic>('/auth/login', data: {}),
      throwsA(isA<DioException>()),
    );
    expect(refreshServer.calls, isEmpty);
    expect(tokens.isLoggedIn, isTrue);
  });

  test('other errors pass through untouched', () async {
    final (dio, _, refreshServer) = build((_) => (400, {'status': 400}));
    await expectLater(
      dio.get<dynamic>('/pos/menu'),
      throwsA(isA<DioException>()),
    );
    expect(refreshServer.calls, isEmpty);
  });
}
