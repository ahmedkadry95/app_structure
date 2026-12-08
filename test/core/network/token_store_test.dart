import 'package:app_structure/core/network/token_store.dart';
import 'package:app_structure/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemorySecureStore store;
  late TokenStore tokens;
  late int notified;

  setUp(() {
    store = InMemorySecureStore();
    tokens = TokenStore(store);
    notified = 0;
    tokens.addListener(() => notified++);
  });

  test('starts logged out', () {
    expect(tokens.isLoggedIn, isFalse);
    expect(tokens.refreshToken, isNull);
  });

  test('save keeps both tokens and notifies on login only', () async {
    await tokens.save(token: 'a1', refreshToken: 'r1');
    expect(tokens.token, 'a1');
    expect(tokens.refreshToken, 'r1');
    expect(await store.read('access_token'), 'a1');
    expect(await store.read('refresh_token'), 'r1');
    expect(notified, 1);

    // التجديد مايصحّيش الراوتر
    await tokens.save(token: 'a2', refreshToken: 'r2');
    expect(tokens.token, 'a2');
    expect(notified, 1);
  });

  test('restore reads what was saved (app restart)', () async {
    await tokens.save(token: 'a1', refreshToken: 'r1');
    final again = TokenStore(store);
    await again.restore();
    expect(again.token, 'a1');
    expect(again.refreshToken, 'r1');
  });

  test('restore survives a broken store', () async {
    final broken = TokenStore(_ThrowingStore());
    await broken.restore();
    expect(broken.isLoggedIn, isFalse);
  });

  test('a temporary password session wakes the router, survives a restart, '
      'and the change wakes it again', () async {
    await tokens.save(
      token: 'a1',
      refreshToken: 'r1',
      mustChangePassword: true,
    );
    expect(tokens.mustChangePassword, isTrue);
    expect(notified, 1);

    final again = TokenStore(store);
    await again.restore();
    expect(again.mustChangePassword, isTrue);

    // تغيير كلمة المرور: توكنات جديدة من غير القيد → الراوتر يصحى
    await tokens.save(token: 'a2', refreshToken: 'r2');
    expect(tokens.mustChangePassword, isFalse);
    expect(await store.read('must_change_password'), isNull);
    expect(notified, 2);
  });

  test('clear forgets the temporary-password flag too', () async {
    await tokens.save(
      token: 'a1',
      refreshToken: 'r1',
      mustChangePassword: true,
    );
    await tokens.clear();
    expect(tokens.mustChangePassword, isFalse);
    expect(await store.read('must_change_password'), isNull);
  });

  test('clear wipes memory and storage; second clear is a no-op', () async {
    await tokens.save(token: 'a1', refreshToken: 'r1');
    await tokens.clear();
    expect(tokens.isLoggedIn, isFalse);
    expect(await store.read('access_token'), isNull);
    expect(notified, 2);
    await tokens.clear();
    expect(notified, 2);
  });
}

class _ThrowingStore implements SecureStore {
  @override
  Future<String?> read(String key) => throw Exception('keychain locked');

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}
