import 'package:bloc/bloc.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/failures.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/get_session_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final GetSessionUseCase getSessionUseCase;
  final ChangePasswordUseCase changePasswordUseCase;

  AuthCubit({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.getSessionUseCase,
    required this.changePasswordUseCase,
  }) : super(const AuthInitial());

  /// كلمة المرور المؤقتة اللي الموظف لسه داخل بيها — في الذاكرة بس، لحد ما
  /// يغيّرها، عشان شاشة التغيير ماتطلبهاش منه تاني. لو التطبيق اتقفل في النص
  /// بتضيع، والشاشة بتطلبها.
  String? _temporaryPassword;

  bool get knowsCurrentPassword => _temporaryPassword != null;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    final result = await loginUseCase(username: username, password: password);
    _temporaryPassword = (result.dataOrNull?.mustChangePassword ?? false)
        ? password
        : null;
    _emitIfOpen(result.when(success: AuthSuccess.new, failure: AuthError.new));
  }

  /// [currentPassword] لو null بيستخدم المؤقتة اللي اتكتبت في الدخول.
  Future<void> changePassword({
    required String newPassword,
    String? currentPassword,
  }) async {
    final current = currentPassword ?? _temporaryPassword;
    if (current == null) {
      _emitIfOpen(const AuthError(UnexpectedFailure()));
      return;
    }
    emit(const AuthLoading());
    final result = await changePasswordUseCase(
      currentPassword: current,
      newPassword: newPassword,
    );
    if (result.isSuccess) _temporaryPassword = null;
    _emitIfOpen(result.when(success: AuthSuccess.new, failure: AuthError.new));
  }

  Future<void> loadSession() async {
    emit(const AuthLoading());
    final result = await getSessionUseCase();
    _emitIfOpen(result.when(success: AuthSuccess.new, failure: AuthError.new));
  }

  Future<void> logout() async {
    _temporaryPassword = null;
    try {
      await logoutUseCase();
      _emitIfOpen(const AuthInitial());
    } catch (e, stackTrace) {
      appLog.error('فشل تسجيل الخروج', e, stackTrace);
      _emitIfOpen(const AuthError(UnexpectedFailure()));
    }
  }

  void _emitIfOpen(AuthState state) {
    if (!isClosed) emit(state);
  }
}
