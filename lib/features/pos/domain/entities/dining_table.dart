import 'package:equatable/equatable.dart';

enum TableStatus { available, occupied, reserved, blocked }

/// ترابيزة في الصالة (من `GET /pos/floor`).
class DiningTable extends Equatable {
  final String id;
  final String number;
  final int seats;
  final TableStatus status;

  /// رقم الطلب المفتوح عليها لو مشغولة.
  final String? checkNo;

  const DiningTable({
    required this.id,
    required this.number,
    this.seats = 0,
    this.status = TableStatus.available,
    this.checkNo,
  });

  bool get isFree => status == TableStatus.available;

  @override
  List<Object?> get props => [id, number, seats, status, checkNo];
}

/// منطقة في الصالة (داخلي، تراس…).
class FloorArea extends Equatable {
  final String code;
  final String nameAr;
  final String nameEn;
  final List<DiningTable> tables;

  const FloorArea({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.tables,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [code, nameAr, nameEn, tables];
}
