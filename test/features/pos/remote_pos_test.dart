import 'package:app_structure/core/network/failures.dart';
import 'package:app_structure/features/pos/data/datasources/pos_remote_data_source.dart';
import 'package:app_structure/features/pos/data/models/remote_models.dart';
import 'package:app_structure/features/pos/data/repositories/remote_pos_repository.dart';
import 'package:app_structure/features/pos/domain/entities/customer.dart';
import 'package:app_structure/features/pos/domain/entities/dining_table.dart';
import 'package:app_structure/features/pos/domain/entities/order.dart';
import 'package:app_structure/features/pos/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements PosRemoteDataSource {}

/// `TouchMenuDto` مختصر (قيم وهمية).
final _menuJson = <String, dynamic>{
  'branchId': 3,
  'defaultDeliveryFee': 25.0,
  'shift': {
    'id': 77,
    'shiftNo': 'SH-77',
    'terminalNameEn': 'Till 1',
    'terminalNameAr': 'كاشير 1',
    'cashier': 'admin',
    'openedAt': '2026-12-08T08:00:00+00:00',
  },
  'categories': [
    {
      'id': 2,
      'nameEn': 'Cold drinks',
      'nameAr': 'مشروبات ساقعة',
      'displayOrder': 2,
    },
    {'id': 1, 'nameEn': 'Hot coffee', 'nameAr': 'قهوة', 'displayOrder': 1},
    {
      'id': 10,
      'parentId': 1,
      'nameEn': 'Espresso',
      'nameAr': 'إسبريسو',
      'displayOrder': 1,
    },
  ],
  'products': [
    {
      'id': 100,
      'categoryId': 10,
      'nameEn': 'Latte',
      'nameAr': 'لاتيه',
      'price': 65.5,
      'available': true,
      'displayOrder': 1,
      'groups': [
        {
          'id': 5,
          'nameEn': 'Milk',
          'nameAr': 'اللبن',
          'min': 1,
          'max': 1,
          'options': [
            {
              'id': 51,
              'nameEn': 'Full',
              'nameAr': 'كامل',
              'price': 0,
              'available': true,
            },
            {
              'id': 52,
              'nameEn': 'Oat',
              'nameAr': 'شوفان',
              'price': 12.25,
              'available': true,
            },
            {
              'id': 53,
              'nameEn': 'Soy',
              'nameAr': 'صويا',
              'price': 10,
              'available': false,
            },
          ],
        },
        {
          'id': 6,
          'nameEn': 'Extras',
          'nameAr': 'إضافات',
          'min': 0,
          'max': 3,
          'options': [
            {
              'id': 61,
              'nameEn': 'Shot',
              'nameAr': 'شوت',
              'price': 15,
              'isDefault': false,
            },
          ],
        },
      ],
    },
    {
      'id': 101,
      'categoryId': 2,
      'nameEn': 'Juice',
      'nameAr': '',
      'price': 40,
      'groups': <Object>[],
    },
    {
      'id': 102,
      'categoryId': 2,
      'nameEn': 'Gone',
      'nameAr': 'خلص',
      'price': 1,
      'available': false,
    },
  ],
  'tenders': [
    {
      'id': 1,
      'code': 'CASH',
      'nameEn': 'Cash',
      'nameAr': 'نقدي',
      'isCash': true,
    },
    {
      'id': 2,
      'code': 'CARD',
      'nameEn': 'Card',
      'nameAr': 'كارت',
      'needsCardNetwork': true,
      'needsReference': true,
    },
  ],
  'cardNetworks': ['VISA', 'MASTERCARD'],
  'reasons': {
    'void': [
      {'code': 'MISTAKE', 'nameEn': 'Mistake', 'nameAr': 'غلط'},
    ],
  },
};

Map<String, dynamic> _check({
  int version = 1,
  List<int> lines = const [],
  double total = 0,
  int? table,
  Map<String, dynamic>? pay,
}) => {
  'id': 900,
  'checkNo': 'C-900',
  'rowVersion': version,
  'diningTableId': table,
  'lines': [
    for (final l in lines) {'id': l, 'state': 'unsent'},
  ],
  'totals': {
    'sub': total,
    'itemsNet': total,
    'serviceCharge': 0,
    'deliveryFee': 0,
    'vat': 0,
    'total': total,
    'cashTotal': total,
  },
  'pay': ?pay,
};

const _latte = Product(
  id: '100',
  categoryId: '1',
  nameAr: 'لاتيه',
  nameEn: 'Latte',
  price: 6550,
);

Order _order(OrderType type, {DiningTable? table, Customer? customer}) => Order(
  id: 'o1',
  number: 1,
  type: type,
  createdAt: DateTime(2026),
  table: table,
  customer: customer,
  lines: const [OrderLine(id: 'l1', product: _latte, quantity: 2)],
);

void main() {
  group('RemoteMenu', () {
    final menu = RemoteMenu.fromJson(_menuJson);

    test(
      'top-level categories only, sorted; sub-category products move up',
      () {
        expect(menu.categories.map((c) => c.id), ['1', '2']);
        expect(menu.categories.first.icon, 'coffee');
        expect(menu.productsIn('1').single.nameEn, 'Latte');
      },
    );

    test('prices in piasters; unavailable items and options dropped', () {
      final latte = menu.products.firstWhere((p) => p.id == '100');
      expect(latte.price, 6550);
      expect(menu.products.any((p) => p.id == '102'), isFalse);
      final milk = latte.modifierGroups.first;
      expect(milk.options.map((o) => o.id), ['51', '52']);
      expect(milk.options[1].price, 1225);
    });

    test('a required group without a default picks its first option', () {
      final latte = menu.products.firstWhere((p) => p.id == '100');
      expect(latte.defaultOptions['5']?.id, '51');
      expect(latte.defaultOptions.containsKey('6'), isFalse);
    });

    test('missing Arabic name falls back to English', () {
      expect(menu.products.firstWhere((p) => p.id == '101').nameAr, 'Juice');
    });

    test('tenders, card networks, shift and void reason', () {
      expect(menu.tenders.first.isCash, isTrue);
      expect(menu.tenders.first.icon, 'cash');
      expect(menu.tenders[1].needsCardNetwork, isTrue);
      expect(menu.tenders[1].needsReference, isTrue);
      expect(menu.tenders[1].icon, 'card');
      expect(menu.cardNetworks, ['VISA', 'MASTERCARD']);
      expect(menu.shift?.number, 'SH-77');
      expect(menu.hasShift, isTrue);
      expect(menu.voidReason, 'MISTAKE');
    });

    test('no shift → hasShift false', () {
      final m = RemoteMenu.fromJson({..._menuJson, 'shift': null});
      expect(m.hasShift, isFalse);
    });
  });

  group('other mappers', () {
    test('shift setup picks the user branch', () {
      final setup = RemoteShift.setupFrom({
        'canOpen': true,
        'branches': [
          {
            'id': 1,
            'nameEn': 'A',
            'nameAr': 'أ',
            'suggestedFloat': 100,
            'terminals': <Object>[],
          },
          {
            'id': 3,
            'nameEn': 'B',
            'nameAr': 'ب',
            'suggestedFloat': 500.5,
            'terminals': [
              {'id': 8, 'code': 'T8', 'nameEn': 'Till 8', 'nameAr': 'كاشير 8'},
            ],
          },
        ],
      }, branchId: 3);
      expect(setup.branchId, '3');
      expect(setup.suggestedFloat, 50050);
      expect(setup.terminals.single.id, '8');
    });

    test('floor areas and statuses', () {
      final areas = RemoteFloor.fromJson({
        'areas': [
          {
            'code': 'IN',
            'nameEn': 'Indoor',
            'nameAr': 'الصالة',
            'tables': [
              {'id': 1, 'tableNo': 'T1', 'seats': 4, 'status': 'available'},
              {
                'id': 2,
                'tableNo': 'T2',
                'seats': 2,
                'status': 'occupied',
                'checkNo': 'C-1',
              },
              {'id': 3, 'tableNo': 'T3', 'seats': 2, 'status': 'reserved'},
            ],
          },
        ],
      });
      final t = areas.single.tables;
      expect(t[0].isFree, isTrue);
      expect(t[1].status, TableStatus.occupied);
      expect(t[1].checkNo, 'C-1');
      expect(t[2].status, TableStatus.reserved);
    });

    test('check totals in piasters; voided lines are not live', () {
      final c = RemoteCheck.fromJson({
        ..._check(total: 150.75, version: 4),
        'lines': [
          {'id': 1, 'state': 'unsent'},
          {'id': 2, 'state': 'voided'},
        ],
      });
      expect(c.total, 15075);
      expect(c.rowVersion, 4);
      expect(c.lineIds, ['1']);
    });

    test('customer phone and address', () {
      final c = RemoteCustomer.fromJson({
        'id': 9,
        'nameEn': 'Mona',
        'nameAr': 'منى',
        'phone': '+201012345678',
        'addresses': [
          {'id': 44, 'street': 'شارع 9', 'city': 'القاهرة'},
        ],
      });
      expect(c.name, 'منى');
      expect(c.phone, '1012345678');
      expect(c.addressId, '44');
      expect(c.address, 'شارع 9، القاهرة');
      expect(RemoteCustomer.localPhone('01012345678'), '1012345678');
      final save = RemoteCustomer.toSave(
        Customer(
          id: '',
          name: 'Ali',
          phone: '1100000000',
          birthday: DateTime(1990, 2, 3),
        ),
      );
      expect(save['phone'], '01100000000');
      expect(save['birthDate'], '1990-02-03');
      expect(save['addresses'], isEmpty);
    });
  });

  group('RemotePosRepository', () {
    late _MockRemote remote;
    late RemotePosRepository repo;

    setUp(() async {
      remote = _MockRemote();
      repo = RemotePosRepository(remote);
      when(remote.getMenu).thenAnswer((_) async => _menuJson);
      await repo.getMenu();
    });

    test('dine-in checkout: open on the table, header, lines', () async {
      when(
        () => remote.openCheck(orderType: 'dine_in', tableId: 5),
      ).thenAnswer((_) async => _check(table: 5));
      when(
        () => remote.updateCheck('900', orderType: 'dine_in', rowVersion: 1),
      ).thenAnswer((_) async => _check(version: 2, table: 5));
      when(
        () => remote.addLine(
          '900',
          productId: 100,
          qty: 2,
          modifierIds: [],
          note: '',
          rowVersion: 2,
        ),
      ).thenAnswer(
        (_) async => _check(version: 3, lines: [1], total: 151, table: 5),
      );

      final result = await repo.checkout(
        _order(
          OrderType.dineIn,
          table: const DiningTable(id: '5', number: '5'),
        ),
      );
      final c = result.dataOrNull!;
      expect(c.checkId, '900');
      expect(c.rowVersion, 3);
      expect(c.total, 15100);
      verifyNever(() => remote.assignTable(any(), any(), any()));
    });

    test('re-checkout voids the old lines first', () async {
      final first = RemoteCheck.fromJson(
        _check(version: 3, lines: [1], total: 151),
      );
      final order = _order(
        OrderType.takeaway,
      ).withCheckout(first, synced: false);
      when(
        () => remote.getCheck('900'),
      ).thenAnswer((_) async => _check(version: 3, lines: [1]));
      when(
        () => remote.voidLine('900', '1', reasonCode: 'MISTAKE', rowVersion: 3),
      ).thenAnswer((_) async => _check(version: 4));
      when(
        () => remote.updateCheck('900', orderType: 'takeaway', rowVersion: 4),
      ).thenAnswer((_) async => _check(version: 5));
      when(
        () => remote.addLine(
          '900',
          productId: 100,
          qty: 2,
          modifierIds: [],
          note: '',
          rowVersion: 5,
        ),
      ).thenAnswer((_) async => _check(version: 6, lines: [2], total: 131));

      final result = await repo.checkout(order, voidReason: 'MISTAKE');
      expect(result.dataOrNull!.lineIds, ['2']);
      verifyNever(() => remote.openCheck(orderType: any(named: 'orderType')));
    });

    test('delivery: customer address from the customer, default fee', () async {
      when(
        () => remote.openCheck(orderType: 'delivery'),
      ).thenAnswer((_) async => _check());
      when(() => remote.getCustomer('9')).thenAnswer(
        (_) async => {
          'id': 9,
          'nameEn': 'Mona',
          'phone': '01000000000',
          'addresses': [
            {'id': 44, 'street': 'x'},
          ],
        },
      );
      when(
        () => remote.updateCheck(
          '900',
          orderType: 'delivery',
          rowVersion: 1,
          customerId: 9,
          deliveryAddressId: 44,
          deliveryFee: 25,
        ),
      ).thenAnswer((_) async => _check(version: 2));
      when(
        () => remote.addLine(
          any(),
          productId: any(named: 'productId'),
          qty: any(named: 'qty'),
          modifierIds: any(named: 'modifierIds'),
          note: any(named: 'note'),
          rowVersion: any(named: 'rowVersion'),
        ),
      ).thenAnswer((_) async => _check(version: 3, lines: [1], total: 156));

      final result = await repo.checkout(
        _order(
          OrderType.delivery,
          customer: const Customer(id: '9', name: 'Mona', phone: '1000000000'),
        ),
      );
      expect(result.isSuccess, isTrue);
    });

    test(
      'placeOrder: open tender, clear stale payments, pay, settle',
      () async {
        final checkout = RemoteCheck.fromJson(
          _check(version: 3, lines: [1], total: 151),
        );
        final order = _order(OrderType.takeaway)
            .withCheckout(checkout)
            .copyWith(
              payments: const [
                Payment(
                  tenderId: '2',
                  amount: 10000,
                  cardNetwork: 'VISA',
                  reference: 'R1',
                ),
                Payment(tenderId: '1', amount: 6000),
              ],
            );
        when(() => remote.openPayment('900', 3)).thenAnswer(
          (_) async => _check(
            version: 4,
            pay: {
              'payments': [
                {'id': 70},
              ],
            },
          ),
        );
        when(
          () => remote.removePayment('900', '70', 4),
        ).thenAnswer((_) async => _check(version: 5));
        when(
          () => remote.addPayment(
            '900',
            tenderTypeId: 2,
            amount: 100,
            cardNetwork: 'VISA',
            reference: 'R1',
            rowVersion: 5,
          ),
        ).thenAnswer((_) async => _check(version: 6));
        when(
          () => remote.addPayment(
            '900',
            tenderTypeId: 1,
            amount: 60,
            rowVersion: 6,
          ),
        ).thenAnswer(
          (_) async => _check(
            version: 7,
            pay: {
              'settled': true,
              'invoiceNo': 'INV-0001',
              'payments': [
                {'id': 71, 'change': 0},
                {'id': 72, 'change': 9},
              ],
            },
          ),
        );

        final result = await repo.placeOrder(order);
        final placed = result.dataOrNull!;
        expect(placed.number, 'INV-0001');
        expect(placed.change, 900);
      },
    );

    test(
      'placeOrder on an unsynced order fails without calling the server',
      () async {
        final result = await repo.placeOrder(_order(OrderType.takeaway));
        expect(result.failureOrNull, const UnexpectedFailure());
        verifyNever(() => remote.openPayment(any(), any()));
      },
    );

    test('not settled after paying → failure', () async {
      final checkout = RemoteCheck.fromJson(
        _check(version: 3, lines: [1], total: 151),
      );
      final order = _order(OrderType.takeaway).withCheckout(checkout);
      when(
        () => remote.openPayment('900', 3),
      ).thenAnswer((_) async => _check(version: 4));
      final result = await repo.placeOrder(order);
      expect(result.isSuccess, isFalse);
    });

    test(
      'cancel: empty check is closed, a check with lines is voided',
      () async {
        final checkout = RemoteCheck.fromJson(_check());
        when(
          () => remote.getCheck('900'),
        ).thenAnswer((_) async => _check(version: 2));
        when(
          () => remote.closeEmpty('900', 2),
        ).thenAnswer((_) async => _check());
        await repo.cancelCheckout(checkout);
        verify(() => remote.closeEmpty('900', 2)).called(1);

        when(
          () => remote.getCheck('900'),
        ).thenAnswer((_) async => _check(version: 3, lines: [1]));
        when(
          () => remote.voidCheck('900', reasonCode: 'X', rowVersion: 3),
        ).thenAnswer((_) async => _check());
        await repo.cancelCheckout(checkout, voidReason: 'X');
        verify(
          () => remote.voidCheck('900', reasonCode: 'X', rowVersion: 3),
        ).called(1);
      },
    );

    test('customers search reads the page rows', () async {
      when(() => remote.searchCustomers('mo')).thenAnswer(
        (_) async => {
          'rows': [
            {'id': 1, 'nameEn': 'Mona', 'phone': '01011111111'},
          ],
        },
      );
      final r = await repo.searchCustomers('mo');
      expect(r.dataOrNull!.single.phone, '1011111111');
    });
  });
}
