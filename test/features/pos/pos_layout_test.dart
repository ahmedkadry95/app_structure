import 'package:app_structure/core/di/injection.dart';
import 'package:app_structure/core/locale/locale_cubit.dart';
import 'package:app_structure/core/theme/app_theme.dart';
import 'package:app_structure/core/theme/theme_cubit.dart';
import 'package:app_structure/features/pos/data/datasources/mock_pos_data_source.dart';
import 'package:app_structure/features/pos/data/repositories/pos_repository_impl.dart';
import 'package:app_structure/features/pos/domain/usecases/get_menu_usecase.dart';
import 'package:app_structure/features/pos/domain/usecases/place_order_usecase.dart';
import 'package:app_structure/features/pos/presentation/cubit/menu_cubit.dart';
import 'package:app_structure/features/pos/presentation/cubit/order_cubit.dart';
import 'package:app_structure/features/pos/presentation/pages/pos_screen.dart';
import 'package:app_structure/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// مقاسات الـ iPad بالـ points: أصغر واحد (mini) وأكبر واحد (Pro 13").
const _sizes = {
  'mini portrait': Size(744, 1133),
  'mini landscape': Size(1133, 744),
  'pro 13 portrait': Size(1032, 1376),
  'pro 13 landscape': Size(1376, 1032),
  'ipad 11 portrait': Size(820, 1180),
};

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await sl.reset();
    final repo = PosRepositoryImpl(MockPosDataSource(latency: Duration.zero));
    sl
      ..registerFactory(() => MenuCubit(getMenuUseCase: GetMenuUseCase(repo)))
      ..registerFactory(
        () => OrderCubit(placeOrderUseCase: PlaceOrderUseCase(repo)),
      )
      ..registerSingleton(prefs);
  });

  for (final locale in const ['ar', 'en']) {
    for (final entry in _sizes.entries) {
      testWidgets('no overflow: ${entry.key} · $locale', (tester) async {
        // الخطوط مش متاحة في الاختبار — نتجاهل خطأ تحميلها بس
        final original = FlutterError.onError;
        FlutterError.onError = (d) {
          if (d.exception.toString().contains('GoogleFonts')) return;
          original?.call(d);
        };
        addTearDown(() => FlutterError.onError = original);

        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final prefs = sl<SharedPreferences>();
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => LocaleCubit(prefs)),
              BlocProvider(create: (_) => ThemeCubit(prefs)),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: Locale(locale),
              supportedLocales: AppL10n.supportedLocales,
              localizationsDelegates: AppL10n.localizationsDelegates,
              home: const PosScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // نضيف كذا صنف عشان لوحة الفاتورة تتملي
        final tiles = find.byType(InkWell);
        for (var i = 0; i < 6; i++) {
          await tester.tap(tiles.at(8 + i), warnIfMissed: false);
        }
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
