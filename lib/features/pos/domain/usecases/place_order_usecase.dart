import '../../../../core/network/result.dart';
import '../entities/order.dart';
import '../repositories/pos_repository.dart';

class PlaceOrderUseCase {
  final PosRepository repository;
  PlaceOrderUseCase(this.repository);

  Future<Result<PlacedOrder>> call({
    required Order order,
    required PaymentMethod method,
    required int tendered,
  }) => repository.placeOrder(order: order, method: method, tendered: tendered);
}
