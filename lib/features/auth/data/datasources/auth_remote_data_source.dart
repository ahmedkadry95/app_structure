import 'package:dio/dio.dart';

import '../../../../core/network/api_error.dart';
import '../models/company_model.dart';
import '../models/session_model.dart';

/// `/api/v1/auth/*` في RestaurantSystem2.
/// مفيش try/catch هنا عمداً — الـ exceptions بتتمسك في `.toResult()`.
class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource(this.dio);

  /// بيتأكد إن كود الشركة موجود قبل الدخول (من غير توكن). كود غلط = 404
  /// برسالة من السيرفر، وشركة موقوفة = 403 برسالة فيها رقم الدعم.
  Future<CompanyModel> findCompany(String code) async {
    final res = await dio.get<dynamic>(
      '/auth/company/${Uri.encodeComponent(code)}',
    );
    final data = unwrapData(res.data);
    if (data is! Map) {
      throw const FormatException('شكل رد غير متوقع من السيرفر');
    }
    return CompanyModel.fromJson(data.cast<String, dynamic>());
  }

  Future<SessionModel> login({
    required String companyCode,
    required String username,
    required String password,
  }) async {
    final res = await dio.post<dynamic>(
      '/auth/login',
      data: {
        'companyCode': companyCode,
        'userName': username,
        'password': password,
      },
    );
    return _session(res.data);
  }

  Future<SessionModel> getSession() async {
    final res = await dio.get<dynamic>('/auth/me');
    return _session(res.data);
  }

  /// بيغيّر كلمة المرور ويرجّع جلسة جديدة (توكنات جديدة، ومن غير قيد
  /// "لازم تغيّر كلمة المرور").
  Future<SessionModel> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await dio.post<dynamic>(
      '/auth/change-password',
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    return _session(res.data);
  }

  Future<void> logout(String refreshToken) =>
      dio.post<dynamic>('/auth/logout', data: {'refreshToken': refreshToken});

  static SessionModel _session(dynamic body) {
    final data = unwrapData(body);
    if (data is! Map) {
      throw const FormatException('شكل رد غير متوقع من السيرفر');
    }
    return SessionModel.fromJson(data.cast<String, dynamic>());
  }
}
