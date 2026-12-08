import 'package:app_structure/core/storage/company_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('save, read back after restart, clear; notifies each change', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = CompanyStore(prefs);
    var notified = 0;
    store.addListener(() => notified++);

    expect(store.hasCompany, isFalse);
    await store.save(code: 'SIJIL', nameAr: 'سجل', nameEn: 'Sijil');
    expect(notified, 1);

    final again = CompanyStore(prefs);
    expect(again.code, 'SIJIL');
    expect(again.nameAr, 'سجل');
    expect(again.nameEn, 'Sijil');

    await store.clear();
    expect(store.hasCompany, isFalse);
    expect(store.nameAr, isEmpty);
    expect(notified, 2);
    await store.clear(); // nothing to clear: no second notice
    expect(notified, 2);
  });

  test('a code saved by the old login screen still counts', () async {
    SharedPreferences.setMockInitialValues({'company_code': 'SIJIL'});
    final store = CompanyStore(await SharedPreferences.getInstance());
    expect(store.hasCompany, isTrue);
    expect(store.nameEn, isEmpty);
  });
}
