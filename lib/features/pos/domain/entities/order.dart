import 'package:equatable/equatable.dart';

import 'product.dart';

/// نسب الفاتورة. الضريبة بتتحسب على (الإجمالي الفرعي + الخدمة).
class PricingPolicy {
  const PricingPolicy._();

  static const int servicePercent = 12;
  static const int vatPercent = 14;
}

enum PaymentMethod { cash, card }

class OrderLine extends Equatable {
  final Product product;
  final int quantity;

  const OrderLine({required this.product, required this.quantity});

  int get total => product.price * quantity;

  OrderLine withQuantity(int quantity) =>
      OrderLine(product: product, quantity: quantity);

  @override
  List<Object?> get props => [product, quantity];
}

/// طلب الكاشير — كل المبالغ بالقرش.
class Order extends Equatable {
  final String id;
  final List<OrderLine> lines;
  final DateTime createdAt;

  const Order({required this.id, required this.lines, required this.createdAt});

  bool get isEmpty => lines.isEmpty;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  int get subtotal => lines.fold(0, (sum, l) => sum + l.total);

  int get service => _percent(subtotal, PricingPolicy.servicePercent);

  int get vat => _percent(subtotal + service, PricingPolicy.vatPercent);

  int get total => subtotal + service + vat;

  static int _percent(int amount, int percent) =>
      (amount * percent / 100).round();

  Order copyWith({List<OrderLine>? lines}) =>
      Order(id: id, lines: lines ?? this.lines, createdAt: createdAt);

  @override
  List<Object?> get props => [id, lines, createdAt];
}

/// اللي بيرجع بعد ما الطلب يتدفع.
class PlacedOrder extends Equatable {
  final String number;
  final int total;
  final PaymentMethod method;
  final int change;

  const PlacedOrder({
    required this.number,
    required this.total,
    required this.method,
    required this.change,
  });

  @override
  List<Object?> get props => [number, total, method, change];
}
