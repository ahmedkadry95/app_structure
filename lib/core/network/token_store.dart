import 'package:flutter/foundation.dart';

import '../logging/app_logger.dart';
import '../storage/secure_store.dart';

/// توكنات RestaurantSystem2: access (JWT قصير العمر) + refresh.
///
/// ومعاها [mustChangePassword]: الدخول بكلمة مرور مؤقتة (موظف جديد) بيدّي
/// توكن السيرفر مش بيقبله غير في تغيير كلمة المرور، فالراوتر بيوقف عند
/// شاشة التغيير لحد ما تتغير — حتى لو التطبيق اتقفل واتفتح تاني.
class TokenStore extends ChangeNotifier {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _mustChangeKey = 'must_change_password';

  final SecureStore _store;

  TokenStore(this._store);

  String? _token;
  String? _refreshToken;

  String? get token => _token;

  String? get refreshToken => _refreshToken;

  bool _mustChangePassword = false;

  bool get isLoggedIn => _token != null;

  bool get mustChangePassword => _mustChangePassword;

  Future<void> restore() async {
    try {
      _token = await _store.read(_accessKey);
      _refreshToken = await _store.read(_refreshKey);
      _mustChangePassword = await _store.read(_mustChangeKey) == 'true';
    } catch (e, stackTrace) {
      appLog.error('فشل قراءة الجلسة من الـ secure storage', e, stackTrace);
      _token = null;
      _refreshToken = null;
      _mustChangePassword = false;
    }
    notifyListeners();
  }

  Future<void> save({
    required String token,
    required String refreshToken,
    bool mustChangePassword = false,
  }) async {
    await _store.write(_accessKey, token);
    await _store.write(_refreshKey, refreshToken);
    if (mustChangePassword) {
      await _store.write(_mustChangeKey, 'true');
    } else {
      await _store.delete(_mustChangeKey);
    }
    final changed = _token == null || _mustChangePassword != mustChangePassword;
    _token = token;
    _refreshToken = refreshToken;
    _mustChangePassword = mustChangePassword;
    // التجديد مش محتاج يصحّي الراوتر — بس الدخول وتغيير كلمة المرور المؤقتة.
    if (changed) notifyListeners();
  }

  Future<void> clear() async {
    if (_token == null && _refreshToken == null) return;
    await _store.delete(_accessKey);
    await _store.delete(_refreshKey);
    await _store.delete(_mustChangeKey);
    _token = null;
    _refreshToken = null;
    _mustChangePassword = false;
    notifyListeners();
  }
}
