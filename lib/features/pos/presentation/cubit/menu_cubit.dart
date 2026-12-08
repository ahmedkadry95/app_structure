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
        success: (menu) => MenuLoaded(menu: menu),
        failure: MenuError.new,
      ),
    );
  }

  /// [categoryId] = null يرجّع لشبكة الأقسام.
  void selectCategory(String? categoryId) {
    final s = state;
    if (s is! MenuLoaded) return;
    emit(MenuLoaded(menu: s.menu, categoryId: categoryId));
  }

  void search(String query) {
    final s = state;
    if (s is! MenuLoaded) return;
    emit(MenuLoaded(menu: s.menu, categoryId: s.categoryId, query: query));
  }
}
