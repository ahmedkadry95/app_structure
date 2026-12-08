import 'package:equatable/equatable.dart';

import 'modifier.dart';

class Product extends Equatable {
  final String id;
  final String categoryId;
  final String nameAr;
  final String nameEn;

  /// الكود اللي بيتكتب في البحث (SKU).
  final String code;

  /// السعر بالقرش (1 جنيه = 100) عشان نتجنب أخطاء الـ double في الفلوس.
  final int price;

  final List<ModifierGroup> modifierGroups;

  const Product({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    required this.nameEn,
    required this.price,
    this.code = '',
    this.modifierGroups = const [],
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  bool get hasModifiers => modifierGroups.isNotEmpty;

  /// الاختيارات الافتراضية لكل مجموعة.
  Map<String, ModifierOption> get defaultOptions => {
    for (final g in modifierGroups)
      if (g.defaultOption != null) g.id: g.defaultOption!,
  };

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameAr.contains(q) ||
        nameEn.toLowerCase().contains(q) ||
        code.toLowerCase().contains(q);
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    nameAr,
    nameEn,
    code,
    price,
    modifierGroups,
  ];
}
