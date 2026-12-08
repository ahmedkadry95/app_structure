import 'package:equatable/equatable.dart';

/// الطلب بعد ما اتبعت للسيرفر: رقمه هناك وإجماليه المحسوب هناك.
///
/// السيرفر (TicketCalculator) هو اللي بيحسب الخدمة والضريبة من إعدادات
/// الفرع، فشاشة الدفع بتعتمد على الأرقام دي مش على الحساب المحلي.
/// كل المبالغ بالقرش.
class Checkout extends Equatable {
  final String checkId;
  final String checkNo;

  /// نسخة الطلب على السيرفر — لازم ترجع مع كل تعديل.
  final int rowVersion;

  final int subtotal;
  final int service;
  final int vat;
  final int deliveryFee;
  final int total;

  /// الإجمالي لو الدفع كاش (بعد التقريب) — ممكن يختلف عن [total].
  final int cashTotal;

  /// السطور الحية على السيرفر (عشان لو رجعنا نعدّل نلغيها).
  final List<String> lineIds;

  const Checkout({
    required this.checkId,
    required this.checkNo,
    required this.rowVersion,
    required this.subtotal,
    required this.service,
    required this.vat,
    required this.total,
    this.deliveryFee = 0,
    int? cashTotal,
    this.lineIds = const [],
  }) : cashTotal = cashTotal ?? total;

  @override
  List<Object?> get props => [
    checkId,
    checkNo,
    rowVersion,
    subtotal,
    service,
    vat,
    deliveryFee,
    total,
    cashTotal,
    lineIds,
  ];
}
