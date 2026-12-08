import 'package:equatable/equatable.dart';

/// المستخدم اللي داخل على RestaurantSystem2 (من `LoginResponseDto`).
///
/// التوكنات مش هنا — مكانها `TokenStore` بس، عشان ماتطلعش في أي لوج.
class Session extends Equatable {
  final String userName;
  final String displayNameAr;
  final String displayNameEn;
  final String companyNameAr;
  final String companyNameEn;
  final int? branchId;
  final String branchNameAr;
  final String branchNameEn;
  final List<String> permissions;
  final bool mustChangePassword;

  const Session({
    required this.userName,
    this.displayNameAr = '',
    this.displayNameEn = '',
    this.companyNameAr = '',
    this.companyNameEn = '',
    this.branchId,
    this.branchNameAr = '',
    this.branchNameEn = '',
    this.permissions = const [],
    this.mustChangePassword = false,
  });

  static String _pick(String lang, String ar, String en) {
    final preferred = lang == 'ar' ? ar : en;
    return preferred.isNotEmpty ? preferred : (lang == 'ar' ? en : ar);
  }

  String displayName(String lang) {
    final name = _pick(lang, displayNameAr, displayNameEn);
    return name.isEmpty ? userName : name;
  }

  String companyName(String lang) => _pick(lang, companyNameAr, companyNameEn);

  String branchName(String lang) => _pick(lang, branchNameAr, branchNameEn);

  bool can(String permission) => permissions.contains(permission);

  @override
  List<Object?> get props => [
    userName,
    displayNameAr,
    displayNameEn,
    companyNameAr,
    companyNameEn,
    branchId,
    branchNameAr,
    branchNameEn,
    permissions,
    mustChangePassword,
  ];

  @override
  String toString() => 'Session($userName, branch: $branchId)';
}
