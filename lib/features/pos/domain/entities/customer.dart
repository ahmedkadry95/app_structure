import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final String id;
  final String name;

  /// رقم الموبايل من غير كود الدولة (مثلاً 1012345678).
  final String phone;
  final DateTime? birthday;
  final DateTime? anniversary;
  final String address;

  /// رقم العنوان على السيرفر (مطلوب للدليفري).
  final String? addressId;
  final String notes;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.birthday,
    this.anniversary,
    this.address = '',
    this.addressId,
    this.notes = '',
  });

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || phone.contains(q);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    birthday,
    anniversary,
    address,
    addressId,
    notes,
  ];
}
