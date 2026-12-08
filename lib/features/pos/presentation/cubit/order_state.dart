import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
import '../../domain/entities/order.dart';

/// حدث لمرة واحدة بيتسمع في الشاشة (SnackBar)، وبعدين بيتمسح.
sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => const [];
}

class OrderPaid extends OrderEvent {
  final PlacedOrder placed;
  const OrderPaid(this.placed);

  @override
  List<Object?> get props => [placed];
}

class OrderHeld extends OrderEvent {
  final int number;
  const OrderHeld(this.number);

  @override
  List<Object?> get props => [number];
}

/// طلب صالة من غير ترابيزة — الشاشة بتفتح اختيار الترابيزة.
class OrderNeedsTable extends OrderEvent {
  const OrderNeedsTable();
}

/// دليفري من غير عميل.
class OrderNeedsCustomer extends OrderEvent {
  const OrderNeedsCustomer();
}

class OrderPaymentFailed extends OrderEvent {
  final Failure failure;
  const OrderPaymentFailed(this.failure);

  @override
  List<Object?> get props => [failure];
}

class OrderState extends Equatable {
  /// null = لسه مختارناش نوع الطلب.
  final Order? current;
  final List<Order> held;

  /// الطلبات اللي اتدفعت في الوردية دي (الأحدث الأول).
  final List<PlacedOrder> completed;
  final bool isPaying;
  final int nextNumber;
  final OrderEvent? event;

  const OrderState({
    this.current,
    this.held = const [],
    this.completed = const [],
    this.isPaying = false,
    this.nextNumber = 1042,
    this.event,
  });

  OrderState copyWith({
    Order? current,
    bool clearCurrent = false,
    List<Order>? held,
    List<PlacedOrder>? completed,
    bool? isPaying,
    int? nextNumber,
    OrderEvent? event,
  }) => OrderState(
    current: clearCurrent ? null : current ?? this.current,
    held: held ?? this.held,
    completed: completed ?? this.completed,
    isPaying: isPaying ?? this.isPaying,
    nextNumber: nextNumber ?? this.nextNumber,
    // الحدث مش بيتنقل — كل emit جديد بيمسحه إلا لو اتبعت صراحةً
    event: event,
  );

  @override
  List<Object?> get props => [
    current,
    held,
    completed,
    isPaying,
    nextNumber,
    event,
  ];
}
