import '../../../../core/network/result.dart';
import '../entities/checkout.dart';
import '../entities/order.dart';
import '../repositories/pos_repository.dart';

class CheckoutUseCase {
  final PosRepository repository;
  CheckoutUseCase(this.repository);

  Future<Result<Checkout>> call(Order order, {String? voidReason}) =>
      repository.checkout(order, voidReason: voidReason);
}

class CancelCheckoutUseCase {
  final PosRepository repository;
  CancelCheckoutUseCase(this.repository);

  Future<Result<void>> call(Checkout checkout, {String? voidReason}) =>
      repository.cancelCheckout(checkout, voidReason: voidReason);
}
