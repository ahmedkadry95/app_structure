import 'package:app_structure/core/network/failures.dart';
import 'package:app_structure/core/network/result.dart';
import 'package:app_structure/features/auth/domain/entities/company.dart';
import 'package:app_structure/features/auth/domain/entities/session.dart';
import 'package:app_structure/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_structure/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:app_structure/features/auth/domain/usecases/forget_company_usecase.dart';
import 'package:app_structure/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:app_structure/features/auth/domain/usecases/login_usecase.dart';
import 'package:app_structure/features/auth/domain/usecases/logout_usecase.dart';
import 'package:app_structure/features/auth/domain/usecases/set_company_usecase.dart';
import 'package:app_structure/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:app_structure/features/auth/presentation/cubit/auth_state.dart';
import 'package:app_structure/features/auth/presentation/cubit/company_cubit.dart';
import 'package:app_structure/features/auth/presentation/cubit/company_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLogin extends Mock implements LoginUseCase {}

class _MockLogout extends Mock implements LogoutUseCase {}

class _MockGetSession extends Mock implements GetSessionUseCase {}

class _MockChangePassword extends Mock implements ChangePasswordUseCase {}

class _MockSetCompany extends Mock implements SetCompanyUseCase {}

class _MockForgetCompany extends Mock implements ForgetCompanyUseCase {}

const _session = Session(
  userName: 'cashier1',
  displayNameAr: 'كاشير',
  branchId: 3,
);

const _temporary = Session(userName: 'new1', mustChangePassword: true);

const _company = Company(code: 'SIJIL', nameAr: 'سجل', nameEn: 'Sijil');

void main() {
  late _MockLogin login;
  late _MockLogout logout;
  late _MockGetSession getSession;
  late _MockChangePassword changePassword;

  AuthCubit build() => AuthCubit(
    loginUseCase: login,
    logoutUseCase: logout,
    getSessionUseCase: getSession,
    changePasswordUseCase: changePassword,
  );

  void stubLogin(Result<Session> result) => when(
    () => login(
      username: any<String>(named: 'username'),
      password: any<String>(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  void stubChange(Result<Session> result) => when(
    () => changePassword(
      currentPassword: any<String>(named: 'currentPassword'),
      newPassword: any<String>(named: 'newPassword'),
    ),
  ).thenAnswer((_) async => result);

  setUp(() {
    login = _MockLogin();
    logout = _MockLogout();
    getSession = _MockGetSession();
    changePassword = _MockChangePassword();
    when(logout.call).thenAnswer((_) async {});
  });

  test('starts in AuthInitial and knows no password', () {
    final cubit = build();
    addTearDown(cubit.close);
    expect(cubit.state, const AuthInitial());
    expect(cubit.knowsCurrentPassword, isFalse);
  });

  blocTest<AuthCubit, AuthState>(
    'login success → [Loading, Success]',
    setUp: () => stubLogin(const Success(_session)),
    build: build,
    act: (c) => c.login(username: 'cashier1', password: 'pw'),
    expect: () => [const AuthLoading(), const AuthSuccess(_session)],
    verify: (c) {
      verify(() => login(username: 'cashier1', password: 'pw')).called(1);
      // كلمة مرور عادية مابتتفضلش في الذاكرة
      expect(c.knowsCurrentPassword, isFalse);
    },
  );

  blocTest<AuthCubit, AuthState>(
    'login failure → [Loading, Error]',
    setUp: () => stubLogin(const Failed(InvalidCredentialsFailure())),
    build: build,
    act: (c) => c.login(username: 'u', password: 'p'),
    expect: () => [
      const AuthLoading(),
      const AuthError(InvalidCredentialsFailure()),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'temporary password: kept for the change screen, sent as current, then forgotten',
    setUp: () {
      stubLogin(const Success(_temporary));
      stubChange(const Success(_session));
    },
    build: build,
    act: (c) async {
      await c.login(username: 'new1', password: 'Temp2345ab');
      expect(c.knowsCurrentPassword, isTrue);
      await c.changePassword(newPassword: 'NewPass1234');
    },
    expect: () => [
      const AuthLoading(),
      const AuthSuccess(_temporary),
      const AuthLoading(),
      const AuthSuccess(_session),
    ],
    verify: (c) {
      verify(
        () => changePassword(
          currentPassword: 'Temp2345ab',
          newPassword: 'NewPass1234',
        ),
      ).called(1);
      expect(c.knowsCurrentPassword, isFalse);
    },
  );

  blocTest<AuthCubit, AuthState>(
    'change refused by the server keeps the temporary password for a retry',
    setUp: () {
      stubLogin(const Success(_temporary));
      stubChange(const Failed(ServerFailure(messageAr: 'ضعيفة')));
    },
    build: build,
    act: (c) async {
      await c.login(username: 'new1', password: 'Temp2345ab');
      await c.changePassword(newPassword: 'short');
    },
    skip: 2,
    expect: () => [
      const AuthLoading(),
      const AuthError(ServerFailure(messageAr: 'ضعيفة')),
    ],
    verify: (c) => expect(c.knowsCurrentPassword, isTrue),
  );

  blocTest<AuthCubit, AuthState>(
    'change after an app restart uses the typed current password',
    setUp: () => stubChange(const Success(_session)),
    build: build,
    act: (c) => c.changePassword(
      currentPassword: 'Temp2345ab',
      newPassword: 'N1234567ab',
    ),
    expect: () => [const AuthLoading(), const AuthSuccess(_session)],
  );

  blocTest<AuthCubit, AuthState>(
    'change with no current password known → Error, nothing sent',
    build: build,
    act: (c) => c.changePassword(newPassword: 'N1234567ab'),
    expect: () => [const AuthError(UnexpectedFailure())],
    verify: (_) => verifyNever(
      () => changePassword(
        currentPassword: any<String>(named: 'currentPassword'),
        newPassword: any<String>(named: 'newPassword'),
      ),
    ),
  );

  blocTest<AuthCubit, AuthState>(
    'loadSession maps /auth/me',
    setUp: () =>
        when(getSession.call).thenAnswer((_) async => const Success(_session)),
    build: build,
    act: (c) => c.loadSession(),
    expect: () => [const AuthLoading(), const AuthSuccess(_session)],
  );

  blocTest<AuthCubit, AuthState>(
    'logout → AuthInitial',
    build: build,
    seed: () => const AuthSuccess(_session),
    act: (c) => c.logout(),
    expect: () => [const AuthInitial()],
  );

  blocTest<AuthCubit, AuthState>(
    'logout that throws → Error(Unexpected)',
    setUp: () => when(logout.call).thenThrow(Exception('boom')),
    build: build,
    act: (c) => c.logout(),
    expect: () => [const AuthError(UnexpectedFailure())],
  );

  test('LoginUseCase trims the user name, not the password', () async {
    final repo = _FakeRepo();
    await LoginUseCase(repo).call(username: ' admin ', password: ' p ');
    expect(repo.args, ['admin', ' p ']);
  });

  test('SetCompanyUseCase trims and upper-cases the code', () async {
    final repo = _FakeRepo();
    await SetCompanyUseCase(repo).call(' sijil ');
    expect(repo.args, ['SIJIL']);
  });

  group('CompanyCubit', () {
    late _MockSetCompany setCompany;
    late _MockForgetCompany forgetCompany;

    CompanyCubit buildCompany() => CompanyCubit(
      setCompanyUseCase: setCompany,
      forgetCompanyUseCase: forgetCompany,
    );

    setUp(() {
      setCompany = _MockSetCompany();
      forgetCompany = _MockForgetCompany();
      when(forgetCompany.call).thenAnswer((_) async {});
    });

    test('exposes the saved company', () {
      when(() => setCompany.savedCompany).thenReturn(_company);
      final cubit = buildCompany();
      addTearDown(cubit.close);
      expect(cubit.saved, _company);
    });

    blocTest<CompanyCubit, CompanyState>(
      'a known code → [Checking, Saved]',
      setUp: () => when(
        () => setCompany(any()),
      ).thenAnswer((_) async => const Success(_company)),
      build: buildCompany,
      act: (c) => c.check('sijil'),
      expect: () => [const CompanyChecking(), const CompanySaved(_company)],
    );

    blocTest<CompanyCubit, CompanyState>(
      'an unknown code → [Checking, Error] with the server message',
      setUp: () => when(() => setCompany(any())).thenAnswer(
        (_) async => const Failed(
          ServerFailure(messageAr: 'لا توجد شركة', statusCode: 404),
        ),
      ),
      build: buildCompany,
      act: (c) => c.check('nope'),
      expect: () => [
        const CompanyChecking(),
        const CompanyError(
          ServerFailure(messageAr: 'لا توجد شركة', statusCode: 404),
        ),
      ],
    );

    blocTest<CompanyCubit, CompanyState>(
      'forget clears the code → Initial',
      build: buildCompany,
      seed: () => const CompanySaved(_company),
      act: (c) => c.forget(),
      expect: () => [const CompanyInitial()],
      verify: (_) => verify(forgetCompany.call).called(1),
    );
  });
}

class _FakeRepo extends Fake implements AuthRepository {
  List<String> args = [];

  @override
  Future<Result<Session>> login({
    required String username,
    required String password,
  }) async {
    args = [username, password];
    return const Success(_session);
  }

  @override
  Future<Result<Company>> setCompany(String code) async {
    args = [code];
    return const Success(_company);
  }
}
