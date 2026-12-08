import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../features/auth/presentation/pages/change_password_screen.dart';
import '../../features/auth/presentation/pages/company_code_screen.dart';
import '../../features/auth/presentation/pages/home_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/pos/presentation/pages/pos_screen.dart';
import '../config/app_config.dart';
import '../config/app_env.dart';
import '../di/injection.dart';
import '../logging/app_logger.dart';
import '../network/token_store.dart';
import '../storage/company_store.dart';

abstract class Routes {
  static const company = '/company';
  static const login = '/login';
  static const changePassword = '/change-password';
  static const home = '/';
  static const session = '/session';
  static const logs = '/logs';
}

/// الترتيب على الجهاز: كود الشركة (مرة واحدة) → الدخول → تغيير كلمة المرور
/// لو مؤقتة → نقطة البيع. كل خطوة بتتحفظ، والراوتر بيسمع للاتنين.
GoRouter createRouter(TokenStore tokenStore, CompanyStore companyStore) =>
    GoRouter(
      refreshListenable: Listenable.merge([tokenStore, companyStore]),
      initialLocation: Routes.home,
      observers: [
        if (AppEnv.current.showDevTools)
          TalkerRouteObserver(sl<AppLogger>().talker),
      ],
      routes: [
        GoRoute(
          path: Routes.company,
          builder: (_, _) => const CompanyCodeScreen(),
        ),
        GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: Routes.changePassword,
          builder: (_, _) => const ChangePasswordScreen(),
        ),
        GoRoute(path: Routes.home, builder: (_, _) => const PosScreen()),
        GoRoute(path: Routes.session, builder: (_, _) => const HomeScreen()),
        if (AppEnv.current.showDevTools)
          GoRoute(
            path: Routes.logs,
            builder: (_, _) => TalkerScreen(talker: sl<AppLogger>().talker),
          ),
      ],
      redirect: (context, state) => gateFor(
        location: state.matchedLocation,
        hasCompany: companyStore.hasCompany,
        loggedIn: tokenStore.isLoggedIn,
        mustChangePassword: tokenStore.mustChangePassword,
      ),
    );

/// فين المفروض الجهاز يكون: null = يفضل مكانه. منفصلة عشان تتختبر من غير راوتر.
@visibleForTesting
String? gateFor({
  required String location,
  required bool hasCompany,
  required bool loggedIn,
  required bool mustChangePassword,
  bool requireLogin = AppConfig.requireLogin,
}) {
  if (location == Routes.logs || !requireLogin) return null;
  String? goTo(String target) => location == target ? null : target;
  if (!loggedIn) return goTo(hasCompany ? Routes.login : Routes.company);
  if (mustChangePassword) return goTo(Routes.changePassword);
  const gates = {Routes.company, Routes.login, Routes.changePassword};
  return gates.contains(location) ? Routes.home : null;
}
