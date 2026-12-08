import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/product.dart';

sealed class MenuState extends Equatable {
  const MenuState();

  @override
  List<Object?> get props => const [];
}

class MenuLoading extends MenuState {
  const MenuLoading();
}

class MenuLoaded extends MenuState {
  final Menu menu;

  /// null = بنعرض شبكة الأقسام.
  final String? categoryId;
  final String query;

  const MenuLoaded({required this.menu, this.categoryId, this.query = ''});

  bool get isSearching => query.trim().isNotEmpty;

  bool get showsCategories => !isSearching && categoryId == null;

  Category? get category =>
      menu.categories.where((c) => c.id == categoryId).firstOrNull;

  List<Product> get visibleProducts {
    if (isSearching) return menu.search(query);
    final id = categoryId;
    return id == null ? const [] : menu.productsIn(id);
  }

  @override
  List<Object?> get props => [menu, categoryId, query];
}

class MenuError extends MenuState {
  final Failure failure;
  const MenuError(this.failure);

  @override
  List<Object?> get props => [failure];
}
