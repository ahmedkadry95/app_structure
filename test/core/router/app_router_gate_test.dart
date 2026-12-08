import 'package:app_structure/core/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? gate(
    String at, {
    bool company = true,
    bool loggedIn = false,
    bool mustChange = false,
  }) => gateFor(
    location: at,
    hasCompany: company,
    loggedIn: loggedIn,
    mustChangePassword: mustChange,
  );

  test('no company code yet → the code screen, whatever was asked', () {
    expect(gate(Routes.home, company: false), Routes.company);
    expect(gate(Routes.login, company: false), Routes.company);
    expect(gate(Routes.company, company: false), isNull);
  });

  test(
    'a saved code, not signed in → login (and the code screen moves on)',
    () {
      expect(gate(Routes.home), Routes.login);
      expect(gate(Routes.company), Routes.login);
      expect(gate(Routes.login), isNull);
    },
  );

  test('signed in with a temporary password → only the change screen', () {
    expect(
      gate(Routes.home, loggedIn: true, mustChange: true),
      Routes.changePassword,
    );
    expect(
      gate(Routes.login, loggedIn: true, mustChange: true),
      Routes.changePassword,
    );
    expect(
      gate(Routes.changePassword, loggedIn: true, mustChange: true),
      isNull,
    );
  });

  test('signed in normally → the gates send you to the POS', () {
    for (final at in [Routes.company, Routes.login, Routes.changePassword]) {
      expect(gate(at, loggedIn: true), Routes.home, reason: at);
    }
    expect(gate(Routes.home, loggedIn: true), isNull);
    expect(gate(Routes.session, loggedIn: true), isNull);
  });

  test('logs and mock mode are never redirected', () {
    expect(gate(Routes.logs, company: false), isNull);
    expect(
      gateFor(
        location: Routes.home,
        hasCompany: false,
        loggedIn: false,
        mustChangePassword: false,
        requireLogin: false,
      ),
      isNull,
    );
  });
}
