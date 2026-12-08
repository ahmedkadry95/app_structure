import 'package:equatable/equatable.dart';

/// الشركة (العميل) اللي الجهاز متسجل لها — من `CompanyCodeDto`.
class Company extends Equatable {
  /// الكود زي ما هو متخزن في السيرفر — ده اللي بيتبعت مع اللوجين.
  final String code;
  final String nameAr;
  final String nameEn;

  const Company({required this.code, this.nameAr = '', this.nameEn = ''});

  /// الاسم باللغة المطلوبة، وإلا التانية، وإلا الكود.
  String name(String lang) {
    final preferred = lang == 'ar' ? nameAr : nameEn;
    final other = lang == 'ar' ? nameEn : nameAr;
    if (preferred.isNotEmpty) return preferred;
    if (other.isNotEmpty) return other;
    return code;
  }

  @override
  List<Object?> get props => [code, nameAr, nameEn];
}
