import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// الشركة اللي الجهاز ده شغال لها: كودها واسمها. بتتسجل مرة واحدة في أول
/// شاشة بعد ما السيرفر يأكد إن الكود موجود، وشاشة الدخول بتعرضها.
///
/// الراوتر بيسمع لها: من غير شركة → شاشة الكود، و"تغيير الكود" بيمسحها.
class CompanyStore extends ChangeNotifier {
  /// نفس المفتاح اللي اللوجين القديم كان بيحفظ فيه، فالجهاز اللي دخل قبل كده
  /// مش هيتسأل عن الكود تاني.
  static const codeKey = 'company_code';
  static const _nameArKey = 'company_name_ar';
  static const _nameEnKey = 'company_name_en';

  final SharedPreferences _prefs;

  CompanyStore(this._prefs);

  String? get code {
    final value = _prefs.getString(codeKey);
    return (value == null || value.isEmpty) ? null : value;
  }

  String get nameAr => _prefs.getString(_nameArKey) ?? '';

  String get nameEn => _prefs.getString(_nameEnKey) ?? '';

  bool get hasCompany => code != null;

  Future<void> save({
    required String code,
    required String nameAr,
    required String nameEn,
  }) async {
    await _prefs.setString(codeKey, code);
    await _prefs.setString(_nameArKey, nameAr);
    await _prefs.setString(_nameEnKey, nameEn);
    notifyListeners();
  }

  Future<void> clear() async {
    if (!hasCompany) return;
    await _prefs.remove(codeKey);
    await _prefs.remove(_nameArKey);
    await _prefs.remove(_nameEnKey);
    notifyListeners();
  }
}
