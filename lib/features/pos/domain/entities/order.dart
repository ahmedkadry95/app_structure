import 'package:equatable/equatable.dart';

import 'checkout.dart';
import 'customer.dart';
import 'dining_table.dart';
import 'modifier.dart';
import 'product.dart';

/// نسب الفاتورة — للبيانات الوهمية وللعرض قبل ما الطلب يتبعت للسيرفر.
///
/// في الحقيقة السيرفر (TicketCalculator في RestaurantSystem2) هو اللي بيحسب
/// الخدمة والضريبة من إعدادات الفرع، والشاشة هتعرض أرقامه.
class PricingPolicy {
  const PricingPolicy._();

  static const int servicePercent = 12;
  static const int vatPercent = 14;

  /// الخدمة على الصالة بس.
  static bool hasService(OrderType type) => type == OrderType.dineIn;
}

enum OrderType { takeaway, dineIn, delivery }

class OrderLine extends Equatable {
  /// كل سطر له id خاص — نفس الصنف بإضافات مختلفة = سطرين.
  final String id;
  final Product product;
  final int quantity;

  /// الاختيار في كل مجموعة: groupId → option.
  final Map<String, ModifierOption> options;
  final String notes;

  const OrderLine({
    required this.id,
    required this.product,
    required this.quantity,
    this.options = const {},
    this.notes = '',
  });

  int get unitPrice =>
      product.price + options.values.fold(0, (sum, o) => sum + o.price);

  int get total => unitPrice * quantity;

  /// نفس الصنف ونفس الإضافات ونفس الملاحظات؟
  bool sameAs(Product p, Map<String, ModifierOption> opts, String note) =>
      product.id == p.id &&
      notes == note &&
      options.length == opts.length &&
      options.entries.every((e) => opts[e.key] == e.value);

  OrderLine copyWith({
    int? quantity,
    Map<String, ModifierOption>? options,
    String? notes,
  }) => OrderLine(
    id: id,
    product: product,
    quantity: quantity ?? this.quantity,
    options: options ?? this.options,
    notes: notes ?? this.notes,
  );

  @override
  List<Object?> get props => [id, product, quantity, options, notes];
}

/// دفعة واحدة — الطلب ممكن يتقسم على أكتر من طريقة دفع.
class Payment extends Equatable {
  final String tenderId;
  final int amount;

  /// شبكة الكارت (لو طريقة الدفع محتاجاها).
  final String? cardNetwork;

  /// رقم العملية (لو طريقة الدفع محتاجاه).
  final String? reference;

  const Payment({
    required this.tenderId,
    required this.amount,
    this.cardNetwork,
    this.reference,
  });

  @override
  List<Object?> get props => [tenderId, amount, cardNetwork, reference];
}

/// طلب الكاشير — كل المبالغ بالقرش.
class Order extends Equatable {
  final String id;

  /// رقم الطلب اللي بيظهر للزبون (#1042).
  final int number;
  final OrderType type;
  final List<OrderLine> lines;
  final Customer? customer;

  /// الترابيزة (للصالة بس).
  final DiningTable? table;
  final List<Payment> payments;
  final DateTime createdAt;

  /// نسخة الطلب على السيرفر (بعد "الدفع").
  final Checkout? checkout;

  /// [checkout] لسه مطابق للطلب؟ أي تعديل بعده بيخليه false.
  final bool synced;

  const Order({
    required this.id,
    required this.number,
    required this.type,
    required this.createdAt,
    this.lines = const [],
    this.customer,
    this.table,
    this.payments = const [],
    this.checkout,
    this.synced = false,
  });

  bool get isEmpty => lines.isEmpty;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  int get subtotal => lines.fold(0, (sum, l) => sum + l.total);

  int get service => PricingPolicy.hasService(type)
      ? _percent(subtotal, PricingPolicy.servicePercent)
      : 0;

  int get vat => _percent(subtotal + service, PricingPolicy.vatPercent);

  int get total => subtotal + service + vat;

  /// اللي هيتدفع فعلاً: رقم السيرفر لو الطلب اتبعت، وإلا الحساب المحلي.
  int get due => synced && checkout != null ? checkout!.total : total;

  int get paid => payments.fold(0, (sum, p) => sum + p.amount);

  /// الباقي على الزبون (لو سالب يبقى في باقي للزبون).
  int get remaining => due - paid;

  static int _percent(int amount, int percent) =>
      (amount * percent / 100).round();

  /// أي تغيير في المحتوى (أصناف، نوع، عميل، ترابيزة) بيلغي [synced].
  Order copyWith({
    OrderType? type,
    List<OrderLine>? lines,
    Customer? customer,
    bool clearCustomer = false,
    DiningTable? table,
    bool clearTable = false,
    List<Payment>? payments,
  }) {
    final changed =
        type != null ||
        lines != null ||
        customer != null ||
        clearCustomer ||
        table != null ||
        clearTable;
    return Order(
      id: id,
      number: number,
      type: type ?? this.type,
      createdAt: createdAt,
      lines: lines ?? this.lines,
      customer: clearCustomer ? null : customer ?? this.customer,
      table: clearTable ? null : table ?? this.table,
      payments: payments ?? this.payments,
      checkout: checkout,
      synced: synced && !changed,
    );
  }

  /// بعد ما السيرفر رجّع نسخته من الطلب. [synced] = false لو الطلب
  /// اتغيّر وإحنا مستنيين الرد (نحتفظ برقمه على السيرفر بس).
  Order withCheckout(Checkout value, {bool synced = true}) => Order(
    id: id,
    number: number,
    type: type,
    createdAt: createdAt,
    lines: lines,
    customer: customer,
    table: table,
    payments: payments,
    checkout: value,
    synced: synced,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    type,
    lines,
    customer,
    table,
    payments,
    createdAt,
    checkout,
    synced,
  ];
}

/// اللي بيرجع بعد ما الطلب يتدفع.
class PlacedOrder extends Equatable {
  final String number;
  final Order order;

  /// الباقي للزبون بالقرش (من الكاش بس).
  final int change;
  final DateTime paidAt;

  const PlacedOrder({
    required this.number,
    required this.order,
    required this.change,
    required this.paidAt,
  });

  int get total => order.due;

  @override
  List<Object?> get props => [number, order, change, paidAt];
}
