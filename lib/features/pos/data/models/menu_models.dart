import '../../domain/entities/category.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/product.dart';

/// JSON → Entity. الشكل هنا مؤقت لحد ما نتفق على عقد
/// `GET /api/v1/pos/menu` (TouchMenuDto) — ساعتها نعدّل الأسماء بس.
class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'].toString(),
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    icon: (json['icon'] as String?) ?? 'restaurant',
  );
}

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.categoryId,
    required super.nameAr,
    required super.nameEn,
    required super.price,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'].toString(),
    categoryId: json['categoryId'].toString(),
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    // السيرفر بيبعت جنيه؛ إحنا بنشتغل بالقرش
    price: ((json['price'] as num) * 100).round(),
  );
}

class MenuModel extends Menu {
  const MenuModel({required super.categories, required super.products});

  factory MenuModel.fromJson(Map<String, dynamic> json) => MenuModel(
    categories: (json['categories'] as List<dynamic>)
        .map((e) => CategoryModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList(),
    products: (json['products'] as List<dynamic>)
        .map((e) => ProductModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList(),
  );
}
