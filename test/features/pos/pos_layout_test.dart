import 'package:app_structure/core/di/injection.dart';
import 'package:app_structure/core/locale/locale_cubit.dart';
import 'package:app_structure/core/theme/app_theme.dart';
import 'package:app_structure/core/theme/theme_cubit.dart';
import 'package:app_structure/features/pos/data/datasources/mock_pos_data_source.dart';
import 'package:app_structure/features/pos/data/repositories/pos_repository_impl.dart';
import 'package:app_structure/features/pos/domain/entities/dining_table.dart';
import 'package:app_structure/features/pos/domain/entities/order.dart';
import 'package:app_structure/features/pos/domain/usecases/checkout_usecases.dart';
import 'package:app_structure/features/pos/domain/usecases/get_menu_usecase.dart';
import 'package:app_structure/features/pos/domain/usecases/place_order_usecase.dart';
import 'package:app_structure/features/pos/domain/usecases/shift_usecases.dart';
import 'package:app_structure/features/pos/presentation/cubit/floor_cubit.dart';
import 'package:app_structure/features/pos/presentation/cubit/menu_cubit.dart';
import 'package:app_structure/features/pos/presentation/cubit/menu_state.dart';
import 'package:app_structure/features/pos/presentation/cubit/order_cubit.dart';
import 'package:app_structure/features/pos/presentation/cubit/shift_cubit.dart';
import 'package:app_structure/features/pos/presentation/pages/pos_screen.dart';
import 'package:app_structure/features/pos/presentation/widgets/menu_browser.dart';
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

  Future<void> register({bool shiftOpen = true}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await sl.reset();
    final repo = PosRepositoryImpl(
      MockPosDataSource(latency: Duration.zero, shiftOpen: shiftOpen),
    );
    sl
      ..registerFactory(() => MenuCubit(getMenuUseCase: GetMenuUseCase(repo)))
      ..registerFactory(
        () => OrderCubit(
          placeOrderUseCase: PlaceOrderUseCase(repo),
          checkoutUseCase: CheckoutUseCase(repo),
          cancelCheckoutUseCase: CancelCheckoutUseCase(repo),
        ),
      )
      ..registerFactory(
        () => ShiftCubit(
          getSetupUseCase: GetShiftSetupUseCase(repo),
          openShiftUseCase: OpenShiftUseCase(repo),
        ),
      )
      ..registerFactory(
        () => FloorCubit(getFloorUseCase: GetFloorUseCase(repo)),
      )
      ..registerSingleton(prefs);
  }

  setUp(register);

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

        // 1) اختيار نوع الطلب
        _expectClean(tester, 'chooser');

        final ctx = tester.element(find.byType(MenuBrowser));
        final orders = ctx.read<OrderCubit>();
        final menu = (ctx.read<MenuCubit>().state as MenuLoaded).menu;

        // 2) طلب صالة فيه أصناف كتير + قسم مفتوح
        orders.start(OrderType.dineIn);
        for (final p in menu.products.take(10)) {
          orders.add(p);
        }
        ctx.read<MenuCubit>().selectCategory(menu.categories.first.id);
        await tester.pumpAndSettle();
        _expectClean(tester, 'order');

        // 3) تفاصيل صنف فيه إضافات
        final withMods = menu.products.firstWhere((p) => p.hasModifiers);
        await tester.longPress(find.text(withMods.name(locale)).first);
        await tester.pumpAndSettle();
        _expectClean(tester, 'editor');
        await tester.tap(find.byIcon(Icons.close).first);
        await tester.pumpAndSettle();

        // 4) الدفع من غير ترابيزة → اختيار الترابيزة
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
        _expectClean(tester, 'table picker');
        expect(find.byType(Dialog), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('table-2')));
        await tester.pumpAndSettle();

        // 5) شاشة الدفع (اتبعت للسيرفر الوهمي)
        _expectClean(tester, 'payment');
        expect(orders.state.current?.synced, isTrue);
        expect(orders.state.current?.table?.number, '2');
      });
    }
  }

  for (final locale in const ['ar', 'en']) {
    for (final entry in _sizes.entries) {
      testWidgets('open shift + tables tab: ${entry.key} · $locale', (
        tester,
      ) async {
        await register(shiftOpen: false);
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
              theme: AppTheme.dark,
              locale: Locale(locale),
              supportedLocales: AppL10n.supportedLocales,
              localizationsDelegates: AppL10n.localizationsDelegates,
              home: const PosScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // مفيش وردية → شاشة فتح الوردية مكان المنيو
        _expectClean(tester, 'open shift');
        expect(find.byType(MenuBrowser), findsNothing);
        await tester.tap(find.byIcon(Icons.lock_open_outlined));
        await tester.pumpAndSettle();
        _expectClean(tester, 'after open');
        expect(find.byType(MenuBrowser), findsOneWidget);

        // تاب الترابيزات → اختيار ترابيزة بيفتح طلب صالة عليها
        await tester.tap(find.byIcon(Icons.table_restaurant_outlined).first);
        await tester.pumpAndSettle();
        _expectClean(tester, 'tables tab');
        await tester.tap(find.byKey(const ValueKey('table-4')));
        await tester.pumpAndSettle();
        _expectClean(tester, 'after table');
        final ctx = tester.element(find.byType(MenuBrowser));
        final order = ctx.read<OrderCubit>().state.current!;
        expect(order.type, OrderType.dineIn);
        expect(order.table, const DiningTable(id: '4', number: '4', seats: 6));
      });
    }
  }
}

/// بيفشّل الاختبار ومعاه اسم الخطوة والـ widget اللي عمل المشكلة.
void _expectClean(WidgetTester tester, String step) {
  final e = tester.takeException();
  if (e == null) return;
  final text = e is FlutterError
      ? e.toStringDeep().split('\n').take(14).join('\n')
      : '$e';
  fail('[$step] $text');
}
