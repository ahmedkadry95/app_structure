import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/failures.dart';
import '../../../../core/network/result.dart';
import '../../../../core/network/result_extension.dart';
import '../../../../core/network/token_store.dart';
import '../../../../core/storage/company_store.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const _branchKey = 'branch_id';

  final AuthRemoteDataSource remote;
  final TokenStore tokenStore;
  final CompanyStore companyStore;
  final SharedPreferences prefs;

  AuthRepositoryImpl(
    this.remote,
    this.tokenStore,
    this.companyStore,
    this.prefs,
  );

  @override
  Company? get savedCompany {
    final code = companyStore.code;
    if (code == null) return null;
    return Company(
      code: code,
      nameAr: companyStore.nameAr,
      nameEn: companyStore.nameEn,
    );
  }

  @override
  int? get currentBranchId => prefs.getInt(_branchKey);

  @override
  Future<Result<Company>> setCompany(String code) =>
      remote.findCompany(code).then((found) async {
        await companyStore.save(
          code: found.code,
          nameAr: found.nameAr,
          nameEn: found.nameEn,
        );
        return Company(
          code: found.code,
          nameAr: found.nameAr,
          nameEn: found.nameEn,
        );
      }).toResult();

  @override
  Future<void> forgetCompany() async {
    await prefs.remove(_branchKey);
    await companyStore.clear();
  }

  @override
  Future<Result<Session>> login({
    required String username,
    required String password,
  }) async {
    final code = companyStore.code;
    // الراوتر مايفتحش شاشة الدخول من غير شركة، فده مايحصلش غير لو اتمسحت
    // في النص.
    if (code == null) return const Failed(UnexpectedFailure());
    return remote
        .login(companyCode: code, username: username, password: password)
        .then(_keep)
        .toResult();
  }

  @override
  Future<Result<Session>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => remote
      .changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      )
      .then(_keep)
      .toResult();

  /// بيحفظ الجلسة الجديدة (الفرع والتوكنات) ويرجّعها من غير التوكنات.
  Future<Session> _keep(SessionModel model) async {
    final branch = model.branchId;
    if (branch != null) await prefs.setInt(_branchKey, branch);
    await tokenStore.save(
      token: model.accessToken,
      refreshToken: model.refreshToken,
      mustChangePassword: model.mustChangePassword,
    );
    return model.toEntity();
  }

  @override
  Future<Result<Session>> getSession() =>
      remote.getSession().then((m) => m.toEntity()).toResult();

  @override
  Future<void> logout() async {
    final refresh = tokenStore.refreshToken;
    if (refresh != null) {
      // لو السيرفر مش موجود نخرج برضه — المهم نمسح التوكنات من الجهاز.
      await remote.logout(refresh).toResult();
    }
    await tokenStore.clear();
  }
}
