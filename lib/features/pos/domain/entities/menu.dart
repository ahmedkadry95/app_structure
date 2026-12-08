import 'package:equatable/equatable.dart';

import 'category.dart';
import 'product.dart';

class Menu extends Equatable {
  final List<Category> categories;
  final List<Product> products;

  const Menu({required this.categories, required this.products});

  List<Product> productsIn(String categoryId) =>
      products.where((p) => p.categoryId == categoryId).toList();

  @override
  List<Object?> get props => [categories, products];
}
