import 'package:bloc/bloc.dart';

import '../../domain/usecases/get_menu_usecase.dart';
import 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  final GetMenuUseCase getMenuUseCase;

  MenuCubit({required this.getMenuUseCase}) : super(const MenuLoading());

  Future<void> load() async {
    emit(const MenuLoading());
    final result = await getMenuUseCase();
    if (isClosed) return;
    emit(
      result.when(
        success: (menu) => MenuLoaded(
          menu: menu,
          selectedCategoryId: menu.categories.isEmpty
              ? ''
              : menu.categories.first.id,
        ),
        failure: MenuError.new,
      ),
    );
  }

  void selectCategory(String categoryId) {
    final current = state;
    if (current is! MenuLoaded) return;
    emit(MenuLoaded(menu: current.menu, selectedCategoryId: categoryId));
  }
}
