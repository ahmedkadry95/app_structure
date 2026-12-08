import 'package:app_structure/features/pos/domain/entities/order.dart';
import 'package:app_structure/features/pos/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

const _latte = Product(
  id: '1',
  categoryId: 'c',
  nameAr: 'لاتيه',
  nameEn: 'Latte',
  price: 7500,
);
const _cake = Product(
  id: '2',
  categoryId: 'c',
  nameAr: 'كيك',
  nameEn: 'Cake',
  price: 9500,
);

void main() {
  test('service 12% on subtotal, VAT 14% on subtotal + service', () {
    final order = Order(
      id: 'o',
      createdAt: DateTime(2026),
      lines: const [
        OrderLine(product: _latte, quantity: 2),
        OrderLine(product: _cake, quantity: 1),
      ],
    );

    expect(order.subtotal, 24500); // 245.00
    expect(order.service, 2940); // 12% = 29.40
    expect(order.vat, 3842); // 14% of 274.40 = 38.416 → 38.42
    expect(order.total, 24500 + 2940 + 3842);
    expect(order.itemCount, 3);
  });

  test('empty order totals are zero', () {
    final order = Order(id: 'o', createdAt: DateTime(2026), lines: const []);
    expect(order.total, 0);
    expect(order.isEmpty, isTrue);
  });
}
