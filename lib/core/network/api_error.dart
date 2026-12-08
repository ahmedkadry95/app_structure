import 'dart:convert';

/// شكل الخطأ اللي RestaurantSystem2 بيرجّعه.
///
/// السيرفر عنده شكلين:
/// - `GeneralResponse` (400/404/409…): `{status, messageAr, messageEn, errorsAr, errorsEn}`
/// - الـ middleware (401/500): `{statusCode, messageAr, messageEn, details}`
///
/// الاتنين فيهم الرسالة بالعربي والإنجليزي، فبنحتفظ بالاتنين والشاشة
/// بتختار حسب لغة التطبيق.
class ApiError {
  final String? messageAr;
  final String? messageEn;

  /// كود الخطأ لو موجود (زي `ChooseTableFirst`) — من أول مفتاح في `errors`.
  final String? code;

  const ApiError({this.messageAr, this.messageEn, this.code});

  bool get hasMessage =>
      (messageAr?.isNotEmpty ?? false) || (messageEn?.isNotEmpty ?? false);

  static ApiError? tryParse(dynamic body) {
    try {
      final decoded = switch (body) {
        final Map<Object?, Object?> m => m,
        final String s when s.isNotEmpty => jsonDecode(s),
        _ => null,
      };
      if (decoded is! Map) return null;

      final errorsAr = _first(decoded['errorsAr']) ?? _first(decoded['errors']);
      final errorsEn = _first(decoded['errorsEn']) ?? _first(decoded['errors']);

      return ApiError(
        messageAr: _text(decoded['messageAr']) ?? errorsAr?.$2,
        messageEn:
            _text(decoded['messageEn']) ??
            _text(decoded['message']) ??
            errorsEn?.$2,
        code: errorsEn?.$1 ?? errorsAr?.$1,
      );
    } catch (_) {
      return null;
    }
  }

  static String? _text(dynamic v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;

  /// أول (مفتاح، رسالة) في قاموس `errors`.
  static (String, String?)? _first(dynamic errors) {
    if (errors is! Map || errors.isEmpty) return null;
    final entry = errors.entries.first;
    final value = entry.value;
    final message = switch (value) {
      final List<dynamic> l when l.isNotEmpty => _text(l.first),
      _ => _text(value),
    };
    return (entry.key.toString(), message);
  }

  @override
  String toString() => '[$code] $messageEn';
}

/// بيفك `GeneralResponse<T>` ويرجّع `data`.
dynamic unwrapData(dynamic body) {
  final decoded = body is String && body.isNotEmpty ? jsonDecode(body) : body;
  if (decoded is Map && decoded.containsKey('data')) return decoded['data'];
  return decoded;
}
