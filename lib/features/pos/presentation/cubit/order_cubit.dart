import 'package:bloc/bloc.dart';

import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/place_order_usecase.dart';
import 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final PlaceOrderUseCase placeOrderUseCase;

  OrderCubit({required this.placeOrderUseCase})
    : super(OrderState(current: _newOrder()));

  static int _seq = 0;

  static Order _newOrder() => Order(
    id: 'local-${DateTime.now().millisecondsSinceEpoch}-${_seq++}',
    lines: const [],
    createdAt: DateTime.now(),
  );

  void add(Product product) {
    final lines = [...state.current.lines];
    final i = lines.indexWhere((l) => l.product.id == product.id);
    if (i == -1) {
      lines.add(OrderLine(product: product, quantity: 1));
    } else {
      lines[i] = lines[i].withQuantity(lines[i].quantity + 1);
    }
    emit(state.copyWith(current: state.current.copyWith(lines: lines)));
  }

  void increment(String productId) => _changeQuantity(productId, 1);

  void decrement(String productId) => _changeQuantity(productId, -1);

  void remove(String productId) {
    final lines = state.current.lines
        .where((l) => l.product.id != productId)
        .toList();
    emit(state.copyWith(current: state.current.copyWith(lines: lines)));
  }

  void _changeQuantity(String productId, int delta) {
    final lines = <OrderLine>[];
    for (final l in state.current.lines) {
      if (l.product.id != productId) {
        lines.add(l);
        continue;
      }
      final q = l.quantity + delta;
      if (q > 0) lines.add(l.withQuantity(q));
    }
    emit(state.copyWith(current: state.current.copyWith(lines: lines)));
  }

  void clear() => emit(state.copyWith(current: _newOrder()));

  /// يركن الطلب الحالي ويفتح طلب جديد.
  void hold() {
    if (state.current.isEmpty) return;
    emit(
      state.copyWith(
        current: _newOrder(),
        held: [...state.held, state.current],
        event: const OrderHeld(),
      ),
    );
  }

  /// يرجّع طلب مركون. لو في طلب شغّال، بيتركن مكانه.
  void resume(String orderId) {
    final target = state.held.where((o) => o.id == orderId).firstOrNull;
    if (target == null) return;
    final held = state.held.where((o) => o.id != orderId).toList();
    if (!state.current.isEmpty) held.add(state.current);
    emit(state.copyWith(current: target, held: held));
  }

  void discardHeld(String orderId) => emit(
    state.copyWith(held: state.held.where((o) => o.id != orderId).toList()),
  );

  /// [tendered] المبلغ اللي الزبون دفعه بالقرش (للكاش بس).
  Future<bool> pay({
    required PaymentMethod method,
    required int tendered,
  }) async {
    final order = state.current;
    if (order.isEmpty || state.isPaying) return false;
    if (method == PaymentMethod.cash && tendered < order.total) return false;

    emit(state.copyWith(isPaying: true));
    final result = await placeOrderUseCase(
      order: order,
      method: method,
      tendered: tendered,
    );
    if (isClosed) return false;

    return result.when(
      success: (placed) {
        emit(
          state.copyWith(
            current: _newOrder(),
            isPaying: false,
            event: OrderPaid(placed),
          ),
        );
        return true;
      },
      failure: (f) {
        emit(state.copyWith(isPaying: false, event: OrderPaymentFailed(f)));
        return false;
      },
    );
  }
}
