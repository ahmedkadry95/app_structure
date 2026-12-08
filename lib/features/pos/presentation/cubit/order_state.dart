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
  const OrderHeld();
}

class OrderPaymentFailed extends OrderEvent {
  final Failure failure;
  const OrderPaymentFailed(this.failure);

  @override
  List<Object?> get props => [failure];
}

class OrderState extends Equatable {
  final Order current;
  final List<Order> held;
  final bool isPaying;
  final OrderEvent? event;

  const OrderState({
    required this.current,
    this.held = const [],
    this.isPaying = false,
    this.event,
  });

  OrderState copyWith({
    Order? current,
    List<Order>? held,
    bool? isPaying,
    OrderEvent? event,
  }) => OrderState(
    current: current ?? this.current,
    held: held ?? this.held,
    isPaying: isPaying ?? this.isPaying,
    // الحدث مش بيتنقل — كل emit جديد بيمسحه إلا لو اتبعت صراحةً
    event: event,
  );

  @override
  List<Object?> get props => [current, held, isPaying, event];
}
