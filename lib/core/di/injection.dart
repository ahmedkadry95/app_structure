import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_session_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/pos/data/datasources/mock_pos_data_source.dart';
import '../../features/pos/data/repositories/pos_repository_impl.dart';
import '../../features/pos/domain/repositories/pos_repository.dart';
import '../../features/pos/domain/usecases/get_menu_usecase.dart';
import '../../features/pos/domain/usecases/place_order_usecase.dart';
import '../../features/pos/presentation/cubit/menu_cubit.dart';
import '../../features/pos/presentation/cubit/order_cubit.dart';
import '../locale/locale_cubit.dart';
import '../logging/app_logger.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import '../network/token_store.dart';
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

  sl.registerLazySingleton(
    () => ApiClient(tokenStore: sl(), networkInfo: sl(), logger: sl()),
  );

  // Auth — Data
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl<ApiClient>().dio));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );

  // Auth — Domain
  sl.registerFactory(() => LoginUseCase(sl()));
  sl.registerFactory(() => LogoutUseCase(sl()));
  sl.registerFactory(() => GetSessionUseCase(sl()));

  // Auth — Presentation
  sl.registerFactory(
    () => AuthCubit(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getSessionUseCase: sl(),
    ),
  );

  // POS — Data
  // TODO(api): بدّل MockPosDataSource بـ PosRemoteDataSource(sl<ApiClient>().dio)
  // لما عقد GET /api/v1/pos/menu يتحسم.
  sl.registerLazySingleton(MockPosDataSource.new);
  sl.registerLazySingleton<PosRepository>(() => PosRepositoryImpl(sl()));

  // POS — Domain
  sl.registerFactory(() => GetMenuUseCase(sl()));
  sl.registerFactory(() => PlaceOrderUseCase(sl()));

  // POS — Presentation
  sl.registerFactory(() => MenuCubit(getMenuUseCase: sl()));
  sl.registerFactory(() => OrderCubit(placeOrderUseCase: sl()));
}
