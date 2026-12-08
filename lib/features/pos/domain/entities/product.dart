import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String categoryId;
  final String nameAr;
  final String nameEn;

  /// السعر بالقرش (1 جنيه = 100) عشان نتجنب أخطاء الـ double في الفلوس.
  final int price;

  const Product({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    required this.nameEn,
    required this.price,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, categoryId, nameAr, nameEn, price];
}
