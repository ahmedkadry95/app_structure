import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/change_password_usecase.dart';
import '../../features/auth/domain/usecases/forget_company_usecase.dart';
import '../../features/auth/domain/usecases/get_session_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/set_company_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/company_cubit.dart';
import '../../features/pos/data/datasources/mock_pos_data_source.dart';
import '../../features/pos/data/datasources/pos_remote_data_source.dart';
import '../../features/pos/data/repositories/pos_repository_impl.dart';
import '../../features/pos/data/repositories/remote_pos_repository.dart';
import '../../features/pos/domain/repositories/pos_repository.dart';
import '../../features/pos/domain/usecases/checkout_usecases.dart';
import '../../features/pos/domain/usecases/customer_usecases.dart';
import '../../features/pos/domain/usecases/get_menu_usecase.dart';
import '../../features/pos/domain/usecases/place_order_usecase.dart';
import '../../features/pos/domain/usecases/shift_usecases.dart';
import '../../features/pos/presentation/cubit/customers_cubit.dart';
import '../../features/pos/presentation/cubit/floor_cubit.dart';
import '../../features/pos/presentation/cubit/menu_cubit.dart';
import '../../features/pos/presentation/cubit/order_cubit.dart';
import '../../features/pos/presentation/cubit/shift_cubit.dart';
import '../config/app_config.dart';
import '../locale/locale_cubit.dart';
import '../logging/app_logger.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import '../network/token_store.dart';
import '../storage/company_store.dart';
import '../storage/secure_store.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  final logger = AppLogger.create();
  appLog = logger;
  sl.registerSingleton(logger);

  // Core
  sl.registerLazySingleton<SecureStore>(
    () => const FlutterSecureStore(FlutterSecureStorage()),
  );
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => NetworkInfo(sl()));

  sl.registerSingleton(await SharedPreferences.getInstance());
  sl.registerFactory(() => LocaleCubit(sl()));
  sl.registerFactory(() => ThemeCubit(sl()));

  final tokenStore = TokenStore(sl());
  await tokenStore.restore();
  sl.registerSingleton(tokenStore);
  sl.registerSingleton(CompanyStore(sl()));

  sl.registerLazySingleton(
    () => ApiClient(tokenStore: sl(), networkInfo: sl(), logger: sl()),
  );

  // Auth — Data
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl<ApiClient>().dio));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl(), sl(), sl()),
  );

  // Auth — Domain
  sl.registerFactory(() => LoginUseCase(sl()));
  sl.registerFactory(() => LogoutUseCase(sl()));
  sl.registerFactory(() => GetSessionUseCase(sl()));
  sl.registerFactory(() => ChangePasswordUseCase(sl()));
  sl.registerFactory(() => SetCompanyUseCase(sl()));
  sl.registerFactory(() => ForgetCompanyUseCase(sl()));

  // Auth — Presentation
  sl.registerFactory(
    () => AuthCubit(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getSessionUseCase: sl(),
      changePasswordUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => CompanyCubit(setCompanyUseCase: sl(), forgetCompanyUseCase: sl()),
  );

  // POS — Data: RestaurantSystem2، أو بيانات وهمية مع USE_MOCK=true.
  if (AppConfig.useMock) {
    sl.registerLazySingleton(MockPosDataSource.new);
    sl.registerLazySingleton<PosRepository>(() => PosRepositoryImpl(sl()));
  } else {
    sl.registerLazySingleton(() => PosRemoteDataSource(sl<ApiClient>().dio));
    sl.registerLazySingleton<PosRepository>(
      () => RemotePosRepository(
        sl(),
        branchId: () => sl<AuthRepository>().currentBranchId,
      ),
    );
  }

  // POS — Domain
  sl.registerFactory(() => GetMenuUseCase(sl()));
  sl.registerFactory(() => PlaceOrderUseCase(sl()));
  sl.registerFactory(() => SearchCustomersUseCase(sl()));
  sl.registerFactory(() => AddCustomerUseCase(sl()));
  sl.registerFactory(() => CheckoutUseCase(sl()));
  sl.registerFactory(() => CancelCheckoutUseCase(sl()));
  sl.registerFactory(() => GetShiftSetupUseCase(sl()));
  sl.registerFactory(() => OpenShiftUseCase(sl()));
  sl.registerFactory(() => GetFloorUseCase(sl()));

  // POS — Presentation
  sl.registerFactory(() => MenuCubit(getMenuUseCase: sl()));
  sl.registerFactory(
    () => OrderCubit(
      placeOrderUseCase: sl(),
      checkoutUseCase: sl(),
      cancelCheckoutUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => ShiftCubit(getSetupUseCase: sl(), openShiftUseCase: sl()),
  );
  sl.registerFactory(() => FloorCubit(getFloorUseCase: sl()));
  sl.registerFactory(
    () => CustomersCubit(searchUseCase: sl(), addUseCase: sl()),
  );
}
