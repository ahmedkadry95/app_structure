import 'package:app_structure/features/auth/data/models/session_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// شكل `LoginResponseDto` من RestaurantSystem2 (قيم وهمية).
const kLoginData = <String, dynamic>{
  'accessToken': 'placeholder-access-token',
  'refreshToken': 'placeholder-refresh-token',
  'expiresAt': '2026-12-08T12:00:00Z',
  'userId': 7,
  'userName': 'cashier1',
  'displayNameEn': 'Cashier One',
  'displayNameAr': 'كاشير واحد',
  'companyId': 1,
  'companyNameEn': 'Demo Co',
  'companyNameAr': 'شركة تجربة',
  'branchId': 3,
  'branchNameEn': 'Downtown',
  'branchNameAr': 'وسط البلد',
  'mustChangePassword': false,
  'permissions': ['pos.view', 'pos.openshift'],
  'roles': ['Cashier'],
};

void main() {
  test('reads the login response', () {
    final m = SessionModel.fromJson(kLoginData);
    expect(m.accessToken, 'placeholder-access-token');
    expect(m.refreshToken, 'placeholder-refresh-token');
    expect(m.branchId, 3);
    expect(m.displayName('ar'), 'كاشير واحد');
    expect(m.displayName('en'), 'Cashier One');
    expect(m.branchName('ar'), 'وسط البلد');
    expect(m.companyName('en'), 'Demo Co');
    expect(m.can('pos.openshift'), isTrue);
    expect(m.can('pos.refund'), isFalse);
  });

  test('reads /auth/me (one display name, no tokens)', () {
    final m = SessionModel.fromJson(const {
      'userName': 'admin',
      'displayName': 'Administrator',
      'branchId': 1,
      'permissions': <String>[],
    });
    expect(m.displayName('ar'), 'Administrator');
    expect(m.accessToken, isEmpty);
  });

  test('display name falls back to the user name', () {
    final m = SessionModel.fromJson(const {'userName': 'u1'});
    expect(m.displayName('ar'), 'u1');
    expect(m.branchId, isNull);
  });

  test('the entity has no tokens and toString never prints them', () {
    final m = SessionModel.fromJson(kLoginData);
    final entity = m.toEntity();
    expect(entity.runtimeType.toString(), 'Session');
    expect(entity.toString(), isNot(contains('placeholder-access')));
    expect(m.toString(), isNot(contains('placeholder-access')));
    expect(entity.toString(), contains('cashier1'));
  });
}
