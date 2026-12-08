import 'package:bloc/bloc.dart';

import '../../domain/entities/customer.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/entities/modifier.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/checkout_usecases.dart';
import '../../domain/usecases/place_order_usecase.dart';
import 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final PlaceOrderUseCase placeOrderUseCase;
  final CheckoutUseCase checkoutUseCase;
  final CancelCheckoutUseCase cancelCheckoutUseCase;

  /// كود سبب الإلغاء من المنيو (لما نشيل سطور اتبعتت للسيرفر).
  String? voidReason;

  OrderCubit({
    required this.placeOrderUseCase,
    required this.checkoutUseCase,
    required this.cancelCheckoutUseCase,
  }) : super(const OrderState());

  static int _seq = 0;

  static String _id(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  Order? get _order => state.current;

  void _update(Order order) => emit(state.copyWith(current: order));

  /// يبدأ طلب جديد بالنوع ده. لو في طلب فيه أصناف بيتعلّق الأول.
  void start(OrderType type) {
    if (_order != null && !_order!.isEmpty) hold();
    emit(
      state.copyWith(
        current: Order(
          id: _id('order'),
          number: state.nextNumber,
          type: type,
          createdAt: DateTime.now(),
        ),
        nextNumber: state.nextNumber + 1,
      ),
    );
  }

  /// يرجع لشاشة اختيار نوع الطلب (زرار "طلب جديد").
  void newOrder() {
    final o = _order;
    if (o != null && !o.isEmpty) {
      hold();
      return;
    }
    emit(state.copyWith(clearCurrent: true));
  }

  void setType(OrderType type) {
    final o = _order;
    if (o != null) _update(o.copyWith(type: type));
  }

  /// الترابيزة (للصالة). null = يشيلها.
  void setTable(DiningTable? table) {
    final o = _order;
    if (o == null) return;
    _update(
      table == null ? o.copyWith(clearTable: true) : o.copyWith(table: table),
    );
  }

  void setCustomer(Customer? customer) {
    final o = _order;
    if (o == null) return;
    _update(
      customer == null
          ? o.copyWith(clearCustomer: true)
          : o.copyWith(customer: customer),
    );
  }

  /// يضيف الصنف بالإضافات الافتراضية ويرجّع id السطر.
  String? add(Product product) => addConfigured(
    product,
    quantity: 1,
    options: product.defaultOptions,
    notes: '',
  );

  /// يضيف الصنف بإضافات وملاحظات محددة. لو مفيش طلب، بيبدأ تيك أواي.
  /// لو نفس الصنف بنفس الإضافات والملاحظات موجود بيزوّد الكمية.
  String? addConfigured(
    Product product, {
    required int quantity,
    required Map<String, ModifierOption> options,
    required String notes,
  }) {
    if (quantity <= 0) return null;
    if (_order == null) start(OrderType.takeaway);
    final o = _order!;
    final lines = [...o.lines];
    final i = lines.indexWhere((l) => l.sameAs(product, options, notes));
    if (i != -1) {
      lines[i] = lines[i].copyWith(quantity: lines[i].quantity + quantity);
      _update(o.copyWith(lines: lines));
      return lines[i].id;
    }
    final line = OrderLine(
      id: _id('line'),
      product: product,
      quantity: quantity,
      options: options,
      notes: notes,
    );
    _update(o.copyWith(lines: [...lines, line]));
    return line.id;
  }

  void updateLine(
    String lineId, {
    required int quantity,
    required Map<String, ModifierOption> options,
    required String notes,
  }) {
    final o = _order;
    if (o == null) return;
    if (quantity <= 0) return removeLine(lineId);
    _update(
      o.copyWith(
        lines: [
          for (final l in o.lines)
            l.id == lineId
                ? l.copyWith(quantity: quantity, options: options, notes: notes)
                : l,
        ],
      ),
    );
  }

  void changeQuantity(String lineId, int delta) {
    final line = _order?.lines.where((l) => l.id == lineId).firstOrNull;
    if (line == null) return;
    updateLine(
      lineId,
      quantity: line.quantity + delta,
      options: line.options,
      notes: line.notes,
    );
  }

  void removeLine(String lineId) {
    final o = _order;
    if (o == null) return;
    _update(o.copyWith(lines: o.lines.where((l) => l.id != lineId).toList()));
  }

  /// يفضّي الأصناف ويسيب نوع الطلب والعميل.
  void clear() {
    final o = _order;
    if (o != null) _update(o.copyWith(lines: const [], payments: const []));
  }

  /// يركن الطلب الحالي ويرجع لاختيار نوع الطلب.
  void hold() {
    final o = _order;
    if (o == null || o.isEmpty) return;
    emit(
      state.copyWith(
        clearCurrent: true,
        held: [
          ...state.held,
          o.copyWith(payments: const []),
        ],
        event: OrderHeld(o.number),
      ),
    );
  }

  /// يرجّع طلب مركون. لو في طلب شغّال فيه أصناف، بيتركن مكانه.
  void resume(String orderId) {
    final target = state.held.where((o) => o.id == orderId).firstOrNull;
    if (target == null) return;
    final held = state.held.where((o) => o.id != orderId).toList();
    final o = _order;
    if (o != null && !o.isEmpty) held.add(o);
    emit(state.copyWith(current: target, held: held));
  }

  void discardHeld(String orderId) {
    final target = state.held.where((o) => o.id == orderId).firstOrNull;
    emit(
      state.copyWith(held: state.held.where((o) => o.id != orderId).toList()),
    );
    // لو كان اتبعت للسيرفر نقفله هناك كمان (مش مستنيين النتيجة).
    final checkout = target?.checkout;
    if (checkout != null) {
      cancelCheckoutUseCase(checkout, voidReason: voidReason);
    }
  }

  // ── الدفع ──

  /// بيبعت الطلب للسيرفر ويجيب الإجمالي الحقيقي قبل شاشة الدفع.
  /// بيرجّع false لو ناقص حاجة (ترابيزة/عميل) أو السيرفر رفض.
  Future<bool> checkout() async {
    final o = _order;
    if (o == null || o.isEmpty || state.isPaying) return false;
    if (o.type == OrderType.dineIn && o.table == null) {
      emit(state.copyWith(event: const OrderNeedsTable()));
      return false;
    }
    if (o.type == OrderType.delivery && o.customer == null) {
      emit(state.copyWith(event: const OrderNeedsCustomer()));
      return false;
    }
    if (o.synced) return true;

    emit(state.copyWith(isPaying: true));
    final result = await checkoutUseCase(o, voidReason: voidReason);
    if (isClosed) return false;
    return result.when(
      success: (checkout) {
        final latest = _order;
        // الكاشير غيّر حاجة وإحنا مستنيين؟ نحفظ رقم الطلب بس من غير synced.
        final updated = latest == null || latest.id != o.id
            ? latest
            : latest.withCheckout(checkout, synced: latest == o);
        emit(state.copyWith(current: updated, isPaying: false));
        return updated?.synced ?? false;
      },
      failure: (f) {
        emit(state.copyWith(isPaying: false, event: OrderPaymentFailed(f)));
        return false;
      },
    );
  }

  void addPayment(
    String tenderId,
    int amount, {
    String? cardNetwork,
    String? reference,
  }) {
    final o = _order;
    if (o == null || amount <= 0) return;
    _update(
      o.copyWith(
        payments: [
          ...o.payments,
          Payment(
            tenderId: tenderId,
            amount: amount,
            cardNetwork: cardNetwork,
            reference: reference,
          ),
        ],
      ),
    );
  }

  void removePayment(int index) {
    final o = _order;
    if (o == null || index < 0 || index >= o.payments.length) return;
    _update(o.copyWith(payments: [...o.payments]..removeAt(index)));
  }

  void clearPayments() {
    final o = _order;
    if (o != null) _update(o.copyWith(payments: const []));
  }

  /// بيقفل الطلب لما المدفوع يغطي الإجمالي.
  Future<bool> complete() async {
    final o = _order;
    if (o == null ||
        o.isEmpty ||
        state.isPaying ||
        !o.synced ||
        o.remaining > 0) {
      return false;
    }
    emit(state.copyWith(isPaying: true));
    final result = await placeOrderUseCase(o);
    if (isClosed) return false;

    return result.when(
      success: (placed) {
        emit(
          state.copyWith(
            clearCurrent: true,
            isPaying: false,
            completed: [placed, ...state.completed],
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
