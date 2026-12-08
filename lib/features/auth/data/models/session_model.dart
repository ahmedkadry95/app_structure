import '../../domain/entities/session.dart';

/// `LoginResponseDto` (اللوجين والتجديد) أو `CurrentUserDto` (`/auth/me`).
class SessionModel extends Session {
  /// موجودين في رد اللوجين بس.
  final String accessToken;
  final String refreshToken;

  const SessionModel({
    required super.userName,
    super.displayNameAr,
    super.displayNameEn,
    super.companyNameAr,
    super.companyNameEn,
    super.branchId,
    super.branchNameAr,
    super.branchNameEn,
    super.permissions,
    super.mustChangePassword,
    this.accessToken = '',
    this.refreshToken = '',
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final displayName = _str(json['displayName']);
    return SessionModel(
      userName: _str(json['userName']),
      displayNameAr: _str(json['displayNameAr'], displayName),
      displayNameEn: _str(json['displayNameEn'], displayName),
      companyNameAr: _str(json['companyNameAr']),
      companyNameEn: _str(json['companyNameEn']),
      branchId: (json['branchId'] as num?)?.toInt(),
      branchNameAr: _str(json['branchNameAr']),
      branchNameEn: _str(json['branchNameEn']),
      permissions: [
        for (final p in (json['permissions'] as List<dynamic>? ?? const []))
          p.toString(),
      ],
      mustChangePassword: json['mustChangePassword'] == true,
      accessToken: _str(json['accessToken']),
      refreshToken: _str(json['refreshToken']),
    );
  }

  static String _str(dynamic v, [String fallback = '']) {
    final s = v?.toString() ?? '';
    return s.isEmpty ? fallback : s;
  }

  /// نسخة من غير التوكنات — دي اللي بتطلع للـ cubit.
  Session toEntity() => Session(
    userName: userName,
    displayNameAr: displayNameAr,
    displayNameEn: displayNameEn,
    companyNameAr: companyNameAr,
    companyNameEn: companyNameEn,
    branchId: branchId,
    branchNameAr: branchNameAr,
    branchNameEn: branchNameEn,
    permissions: permissions,
    mustChangePassword: mustChangePassword,
  );
}
