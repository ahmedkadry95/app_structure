import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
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
  final String selectedCategoryId;

  const MenuLoaded({required this.menu, required this.selectedCategoryId});

  List<Product> get visibleProducts => menu.productsIn(selectedCategoryId);

  @override
  List<Object?> get props => [menu, selectedCategoryId];
}

class MenuError extends MenuState {
  final Failure failure;
  const MenuError(this.failure);

  @override
  List<Object?> get props => [failure];
}
