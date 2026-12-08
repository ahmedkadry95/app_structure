import 'package:app_structure/features/pos/domain/entities/modifier.dart';
import 'package:app_structure/features/pos/domain/entities/order.dart';
import 'package:app_structure/features/pos/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

const _large = ModifierOption(
  id: 'l',
  nameAr: 'كبير',
  nameEn: 'Large',
  price: 1000,
);

const _latte = Product(
  id: 'latte',
  categoryId: 'hot',
  nameAr: 'لاتيه',
  nameEn: 'Latte',
  price: 6000,
  code: 'HOT101',
);

Order _order(OrderType type, List<OrderLine> lines, [List<Payment>? pay]) =>
    Order(
      id: 'o',
      number: 1,
      type: type,
      createdAt: DateTime(2026),
      lines: lines,
      payments: pay ?? const [],
    );

void main() {
  test('line price includes the modifier price', () {
    const line = OrderLine(
      id: '1',
      product: _latte,
      quantity: 2,
      options: {'size': _large},
    );
    expect(line.unitPrice, 7000);
    expect(line.total, 14000);
  });

  test('takeaway has VAT only, no service', () {
    final o = _order(OrderType.takeaway, const [
      OrderLine(id: '1', product: _latte, quantity: 1),
    ]);
    expect(o.service, 0);
    expect(o.vat, 840); // 14٪ من 60
    expect(o.total, 6840);
  });

  test('dine-in adds service before VAT', () {
    final o = _order(OrderType.dineIn, const [
      OrderLine(id: '1', product: _latte, quantity: 1),
    ]);
    expect(o.service, 720); // 12٪
    expect(o.vat, 941); // 14٪ من 67.20
    expect(o.total, 6000 + 720 + 941);
  });

  test('remaining goes negative when cash covers more than the total', () {
    final o = _order(
      OrderType.takeaway,
      const [OrderLine(id: '1', product: _latte, quantity: 1)],
      const [
        Payment(tenderId: 'card', amount: 3000),
        Payment(tenderId: 'cash', amount: 5000),
      ],
    );
    expect(o.paid, 8000);
    expect(o.remaining, 6840 - 8000);
  });

  test('search matches Arabic, English and the code', () {
    expect(_latte.matches('لاتيه'), isTrue);
    expect(_latte.matches('lat'), isTrue);
    expect(_latte.matches('hot1'), isTrue);
    expect(_latte.matches('شاي'), isFalse);
  });
}
