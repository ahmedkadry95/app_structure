import 'package:app_structure/core/network/result.dart';
import 'package:app_structure/features/pos/domain/entities/order.dart';
import 'package:app_structure/features/pos/domain/entities/product.dart';
import 'package:app_structure/features/pos/domain/usecases/place_order_usecase.dart';
import 'package:app_structure/features/pos/presentation/cubit/order_cubit.dart';
import 'package:app_structure/features/pos/presentation/cubit/order_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlaceOrder extends Mock implements PlaceOrderUseCase {}

class _FakeOrder extends Fake implements Order {}

const _tea = Product(
  id: 't',
  categoryId: 'c',
  nameAr: 'شاي',
  nameEn: 'Tea',
  price: 3000,
);

void main() {
  late _MockPlaceOrder placeOrder;
  late OrderCubit cubit;

  setUpAll(() {
    registerFallbackValue(_FakeOrder());
    registerFallbackValue(PaymentMethod.cash);
  });

  setUp(() {
    placeOrder = _MockPlaceOrder();
    cubit = OrderCubit(placeOrderUseCase: placeOrder);
  });

  tearDown(() => cubit.close());

  test('adding the same product twice bumps the quantity', () {
    cubit
      ..add(_tea)
      ..add(_tea);
    expect(cubit.state.current.lines.single.quantity, 2);
  });

  test('decrement to zero removes the line', () {
    cubit
      ..add(_tea)
      ..decrement('t');
    expect(cubit.state.current.isEmpty, isTrue);
  });

  test('hold parks the order and resume brings it back', () {
    cubit
      ..add(_tea)
      ..hold();
    expect(cubit.state.current.isEmpty, isTrue);
    expect(cubit.state.held, hasLength(1));
    expect(cubit.state.event, isA<OrderHeld>());

    cubit.resume(cubit.state.held.single.id);
    expect(cubit.state.current.lines.single.product, _tea);
    expect(cubit.state.held, isEmpty);
  });

  test('cash payment below the total is refused', () async {
    cubit.add(_tea);
    final ok = await cubit.pay(method: PaymentMethod.cash, tendered: 100);
    expect(ok, isFalse);
    verifyNever(
      () => placeOrder(
        order: any(named: 'order'),
        method: any(named: 'method'),
        tendered: any(named: 'tendered'),
      ),
    );
  });

  test('successful payment starts a new order and reports change', () async {
    cubit.add(_tea);
    final total = cubit.state.current.total;
    when(
      () => placeOrder(
        order: any(named: 'order'),
        method: any(named: 'method'),
        tendered: any(named: 'tendered'),
      ),
    ).thenAnswer(
      (_) async => Success(
        PlacedOrder(
          number: '1001',
          total: total,
          method: PaymentMethod.cash,
          change: 10000 - total,
        ),
      ),
    );

    final ok = await cubit.pay(method: PaymentMethod.cash, tendered: 10000);

    expect(ok, isTrue);
    expect(cubit.state.current.isEmpty, isTrue);
    expect(cubit.state.event, isA<OrderPaid>());
  });
}
