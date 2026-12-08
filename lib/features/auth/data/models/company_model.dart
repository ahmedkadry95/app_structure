import '../../domain/entities/company.dart';

/// `CompanyCodeDto` من `GET /auth/company/{code}`.
class CompanyModel extends Company {
  const CompanyModel({required super.code, super.nameAr, super.nameEn});

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel(
    code: json['code']?.toString() ?? '',
    nameAr: json['nameAr']?.toString() ?? '',
    nameEn: json['nameEn']?.toString() ?? '',
  );
}
