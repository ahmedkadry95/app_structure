import 'package:equatable/equatable.dart';

import 'category.dart';
import 'product.dart';
import 'shift.dart';
import 'tender.dart';

class Menu extends Equatable {
  final List<Category> categories;
  final List<Product> products;
  final List<Tender> tenders;

  /// شبكات الكروت المقبولة (للدفع بالكارت).
  final List<String> cardNetworks;

  /// الوردية المفتوحة — لو null لازم تتفتح الأول.
  final Shift? shift;

  /// كود سبب الإلغاء الافتراضي (لما نشيل سطور من طلب على السيرفر).
  final String? voidReason;

  const Menu({
    required this.categories,
    required this.products,
    this.tenders = const [],
    this.cardNetworks = const [],
    this.shift,
    this.voidReason,
  });

  bool get hasShift => shift != null;

  List<Product> productsIn(String categoryId) =>
      products.where((p) => p.categoryId == categoryId).toList();

  List<Product> search(String query) =>
      products.where((p) => p.matches(query)).toList();

  @override
  List<Object?> get props => [
    categories,
    products,
    tenders,
    cardNetworks,
    shift,
    voidReason,
  ];
}
