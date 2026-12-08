import 'package:app_structure/core/network/api_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiError.tryParse', () {
    test('middleware shape (401/500): statusCode + both messages', () {
      final e = ApiError.tryParse({
        'statusCode': 401,
        'message': 'رسالة',
        'messageAr': 'كود الشركة غلط',
        'messageEn': 'Wrong company code',
        'details': null,
      })!;
      expect(e.messageAr, 'كود الشركة غلط');
      expect(e.messageEn, 'Wrong company code');
      expect(e.hasMessage, isTrue);
    });

    test('GeneralResponse shape: falls back to the first error + its key', () {
      final e = ApiError.tryParse({
        'status': 400,
        'errorsAr': {
          'ChooseTableFirst': ['اختار ترابيزة الأول'],
        },
        'errorsEn': {
          'ChooseTableFirst': ['Choose a table first'],
        },
      })!;
      expect(e.code, 'ChooseTableFirst');
      expect(e.messageAr, 'اختار ترابيزة الأول');
      expect(e.messageEn, 'Choose a table first');
    });

    test('a JSON string body is decoded', () {
      final e = ApiError.tryParse('{"messageEn":"x","messageAr":"س"}')!;
      expect(e.messageEn, 'x');
    });

    test('garbage gives null or no message, never throws', () {
      expect(ApiError.tryParse(null), isNull);
      expect(ApiError.tryParse('<html>'), isNull);
      expect(ApiError.tryParse(42), isNull);
      expect(ApiError.tryParse(<String, dynamic>{})!.hasMessage, isFalse);
    });
  });

  test('unwrapData returns data from the envelope, or the body as-is', () {
    expect(
      unwrapData({
        'status': 200,
        'data': {'a': 1},
      }),
      {'a': 1},
    );
    expect(unwrapData('{"data":[1,2]}'), [1, 2]);
    expect(unwrapData({'a': 1}), {'a': 1});
  });
}
