import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;

  /// اسم أيقونة Material — الشاشة بتحوّله لـ IconData.
  final String icon;

  const Category({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameAr, nameEn, icon];
}
