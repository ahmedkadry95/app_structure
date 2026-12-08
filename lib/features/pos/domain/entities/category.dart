import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;

  /// اسم أيقونة Material — الشاشة بتحوّله لـ IconData.
  final String icon;

  /// لون القسم من السيرفر (#RRGGBB) لو متحدد.
  final String? colorHex;

  const Category({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    this.colorHex,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameAr, nameEn, icon, colorHex];
}
