import '../../../../core/network/result.dart';
import '../entities/menu.dart';
import '../repositories/pos_repository.dart';

class GetMenuUseCase {
  final PosRepository repository;
  GetMenuUseCase(this.repository);

  Future<Result<Menu>> call() => repository.getMenu();
}
