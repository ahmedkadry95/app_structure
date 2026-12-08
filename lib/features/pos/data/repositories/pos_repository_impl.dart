import '../../../../core/network/result.dart';
import '../../../../core/network/result_extension.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/mock_pos_data_source.dart';

class PosRepositoryImpl implements PosRepository {
  final MockPosDataSource source;

  PosRepositoryImpl(this.source);

  @override
  Future<Result<Menu>> getMenu() => source.getMenu().toResult();

  @override
  Future<Result<PlacedOrder>> placeOrder({
    required Order order,
    required PaymentMethod method,
    required int tendered,
  }) => source
      .placeOrder(order: order, method: method)
      .then(
        (number) => PlacedOrder(
          number: number,
          total: order.total,
          method: method,
          change: method == PaymentMethod.cash ? tendered - order.total : 0,
        ),
      )
      .toResult();
}
