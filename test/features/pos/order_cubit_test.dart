import 'package:app_structure/core/network/result.dart';
import 'package:app_structure/core/network/failures.dart';
import 'package:app_structure/features/pos/domain/entities/checkout.dart';
import 'package:app_structure/features/pos/domain/entities/customer.dart';
import 'package:app_structure/features/pos/domain/entities/dining_table.dart';
import 'package:app_structure/features/pos/domain/entities/modifier.dart';
import 'package:app_structure/features/pos/domain/entities/order.dart';
import 'package:app_structure/features/pos/domain/entities/product.dart';
import 'package:app_structure/features/pos/domain/usecases/checkout_usecases.dart';
import 'package:app_structure/features/pos/domain/usecases/place_order_usecase.dart';
import 'package:app_structure/features/pos/presentation/cubit/order_cubit.dart';
import 'package:app_structure/features/pos/presentation/cubit/order_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlaceOrder extends Mock implements PlaceOrderUseCase {}

class _MockCheckout extends Mock implements CheckoutUseCase {}

class _MockCancel extends Mock implements CancelCheckoutUseCase {}

class _FakeOrder extends Fake implements Order {}

class _FakeCheckout extends Fake implements Checkout {}

/// "السيرفر" بيحسب إجمالي مختلف عن المحلي (ضريبة الفرع 15%).
Checkout _serverCheckout(Order o, {String id = 'chk-1'}) => Checkout(
  checkId: id,
  checkNo: 'C-${o.number}',
  rowVersion: 3,
  subtotal: o.subtotal,
  service: 0,
  vat: (o.subtotal * 0.15).round(),
  total: o.subtotal + (o.subtotal * 0.15).round(),
);

const _hot = ModifierOption(id: 'hot', nameAr: 'سخن', nameEn: 'Hot');
const _iced = ModifierOption(id: 'iced', nameAr: 'ساقع', nameEn: 'Iced');

const _tea = Product(
  id: 't',
  categoryId: 'c',
  nameAr: 'شاي',
  nameEn: 'Tea',
  price: 3000,
  modifierGroups: [
    ModifierGroup(
      id: 'temp',
      nameAr: 'الحرارة',
      nameEn: 'Temperature',
      options: [_hot, _iced],
      defaultOptionId: 'hot',
    ),
  ],
);

void main() {
  late _MockPlaceOrder placeOrder;
  late _MockCheckout checkout;
  late _MockCancel cancel;
  late OrderCubit cubit;

  setUpAll(() {
    registerFallbackValue(_FakeOrder());
    registerFallbackValue(_FakeCheckout());
  });

  setUp(() {
    placeOrder = _MockPlaceOrder();
    checkout = _MockCheckout();
    cancel = _MockCancel();
    when(
      () => checkout(any(), voidReason: any(named: 'voidReason')),
    ).thenAnswer(
      (inv) async =>
          Success(_serverCheckout(inv.positionalArguments.first as Order)),
    );
    when(
      () => cancel(any(), voidReason: any(named: 'voidReason')),
    ).thenAnswer((_) async => const Success(null));
    cubit = OrderCubit(
      placeOrderUseCase: placeOrder,
      checkoutUseCase: checkout,
      cancelCheckoutUseCase: cancel,
    );
  });

  tearDown(() => cubit.close());

  Order current() => cubit.state.current!;

  test('starts with no order, then the chosen type', () {
    expect(cubit.state.current, isNull);
    cubit.start(OrderType.dineIn);
    expect(current().type, OrderType.dineIn);
    expect(current().number, 1042);
  });

  test('adding a product with no order starts a takeaway', () {
    cubit.add(_tea);
    expect(current().type, OrderType.takeaway);
    expect(current().lines.single.options['temp'], _hot);
  });

  test('same product + same options merges; different options split', () {
    cubit
      ..start(OrderType.takeaway)
      ..add(_tea)
      ..add(_tea)
      ..addConfigured(
        _tea,
        quantity: 1,
        options: const {'temp': _iced},
        notes: '',
      );
    expect(current().lines, hasLength(2));
    expect(current().lines.first.quantity, 2);
  });

  test('updateLine to zero removes the line', () {
    cubit.start(OrderType.takeaway);
    final id = cubit.add(_tea)!;
    cubit.updateLine(id, quantity: 0, options: const {}, notes: '');
    expect(current().isEmpty, isTrue);
  });

  test('new order holds the current one and resume brings it back', () {
    cubit
      ..start(OrderType.takeaway)
      ..add(_tea)
      ..newOrder();
    expect(cubit.state.current, isNull);
    expect(cubit.state.held, hasLength(1));
    expect(cubit.state.event, isA<OrderHeld>());

    cubit.resume(cubit.state.held.single.id);
    expect(current().lines.single.product, _tea);
    expect(cubit.state.held, isEmpty);
  });

  test('complete refuses while something is still remaining', () async {
    cubit
      ..start(OrderType.takeaway)
      ..add(_tea)
      ..addPayment('card', 1000);
    expect(await cubit.complete(), isFalse);
    verifyNever(() => placeOrder(any()));
  });

  test('split payment completes and records the paid order', () async {
    when(() => placeOrder(any())).thenAnswer((inv) async {
      final o = inv.positionalArguments.first as Order;
      return Success(
        PlacedOrder(
          number: '${o.number}',
          order: o,
          change: -o.remaining,
          paidAt: DateTime(2026),
        ),
      );
    });
    cubit
      ..start(OrderType.takeaway)
      ..add(_tea);
    expect(await cubit.checkout(), isTrue);
    final total = current().due; // رقم السيرفر: 30 + 15% = 34.50
    expect(total, 3450);
    cubit
      ..addPayment('card', 2000)
      ..addPayment('cash', 2000);
    expect(current().remaining, total - 4000);

    expect(await cubit.complete(), isTrue);
    expect(cubit.state.current, isNull);
    expect(cubit.state.completed.single.change, 4000 - total);
    expect(cubit.state.event, isA<OrderPaid>());
  });

  test('removePayment takes the payment off', () {
    cubit
      ..start(OrderType.takeaway)
      ..add(_tea)
      ..addPayment('card', 1000)
      ..removePayment(0);
    expect(current().payments, isEmpty);
  });

  group('checkout (server)', () {
    test('dine-in without a table asks for one and calls nothing', () async {
      cubit
        ..start(OrderType.dineIn)
        ..add(_tea);
      expect(await cubit.checkout(), isFalse);
      expect(cubit.state.event, const OrderNeedsTable());
      verifyNever(() => checkout(any(), voidReason: any(named: 'voidReason')));
    });

    test('delivery without a customer asks for one', () async {
      cubit
        ..start(OrderType.delivery)
        ..add(_tea);
      expect(await cubit.checkout(), isFalse);
      expect(cubit.state.event, const OrderNeedsCustomer());
    });

    test(
      'with a table: synced, due = server total, void reason passed',
      () async {
        cubit
          ..voidReason = 'MISTAKE'
          ..start(OrderType.dineIn)
          ..add(_tea)
          ..setTable(const DiningTable(id: '5', number: '5'));
        expect(await cubit.checkout(), isTrue);
        expect(current().synced, isTrue);
        expect(current().checkout!.checkId, 'chk-1');
        expect(current().due, 3450);
        expect(current().table!.number, '5');
        verify(() => checkout(any(), voidReason: 'MISTAKE')).called(1);
        expect(cubit.state.isPaying, isFalse);
      },
    );

    test('a second checkout on an unchanged order is free', () async {
      cubit
        ..start(OrderType.takeaway)
        ..add(_tea);
      await cubit.checkout();
      await cubit.checkout();
      verify(
        () => checkout(any(), voidReason: any(named: 'voidReason')),
      ).called(1);
    });

    test('editing after checkout keeps the check id but unsyncs', () async {
      cubit
        ..start(OrderType.takeaway)
        ..add(_tea);
      await cubit.checkout();
      cubit.add(_tea);
      expect(current().synced, isFalse);
      expect(current().checkout!.checkId, 'chk-1');
      expect(current().due, current().total);
      expect(await cubit.complete(), isFalse);
    });

    test('payments do not unsync the order', () async {
      cubit
        ..start(OrderType.takeaway)
        ..add(_tea);
      await cubit.checkout();
      cubit.addPayment('card', 100, cardNetwork: 'VISA', reference: '123');
      expect(current().synced, isTrue);
      expect(current().payments.single.cardNetwork, 'VISA');
      expect(current().payments.single.reference, '123');
    });

    test('server refusal becomes a payment-failed event', () async {
      when(
        () => checkout(any(), voidReason: any(named: 'voidReason')),
      ).thenAnswer(
        (_) async => const Failed(ServerFailure(messageEn: 'No open shift')),
      );
      cubit
        ..start(OrderType.takeaway)
        ..add(_tea);
      expect(await cubit.checkout(), isFalse);
      expect(cubit.state.event, isA<OrderPaymentFailed>());
      expect(current().synced, isFalse);
      expect(cubit.state.isPaying, isFalse);
    });

    test('complete refuses an order that was never sent', () async {
      cubit
        ..start(OrderType.takeaway)
        ..add(_tea)
        ..addPayment('cash', 100000);
      expect(await cubit.complete(), isFalse);
      verifyNever(() => placeOrder(any()));
    });

    test(
      'discarding a held order that reached the server cancels it',
      () async {
        cubit
          ..start(OrderType.takeaway)
          ..add(_tea);
        await cubit.checkout();
        final id = current().id;
        cubit
          ..hold()
          ..discardHeld(id);
        verify(
          () => cancel(any(), voidReason: any(named: 'voidReason')),
        ).called(1);
      },
    );

    test('discarding a local-only held order calls nothing', () {
      cubit
        ..start(OrderType.takeaway)
        ..add(_tea);
      final id = current().id;
      cubit
        ..hold()
        ..discardHeld(id);
      verifyNever(() => cancel(any(), voidReason: any(named: 'voidReason')));
    });

    test('a customer is kept with its address id', () {
      cubit
        ..start(OrderType.delivery)
        ..setCustomer(
          const Customer(
            id: '9',
            name: 'Mona',
            phone: '1000000000',
            addressId: '44',
          ),
        );
      expect(current().customer!.addressId, '44');
    });
  });
}
