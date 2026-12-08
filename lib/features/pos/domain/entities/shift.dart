import 'package:equatable/equatable.dart';

/// الوردية المفتوحة على الفرع — من غيرها السيرفر مش بيقبل طلبات.
class Shift extends Equatable {
  final String id;
  final String number;
  final String terminalNameAr;
  final String terminalNameEn;
  final String cashier;
  final DateTime? openedAt;

  const Shift({
    required this.id,
    required this.number,
    this.terminalNameAr = '',
    this.terminalNameEn = '',
    this.cashier = '',
    this.openedAt,
  });

  String terminalName(String languageCode) =>
      languageCode == 'ar' ? terminalNameAr : terminalNameEn;

  @override
  List<Object?> get props => [
    id,
    number,
    terminalNameAr,
    terminalNameEn,
    cashier,
    openedAt,
  ];
}

/// جهاز كاشير (ماكينة) في الفرع.
class Terminal extends Equatable {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;

  const Terminal({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, code, nameAr, nameEn];
}

/// اللي محتاجينه عشان نفتح وردية من الـ iPad.
class ShiftSetup extends Equatable {
  final String branchId;
  final String branchNameAr;
  final String branchNameEn;
  final List<Terminal> terminals;

  /// العهدة المقترحة بالقرش.
  final int suggestedFloat;

  /// المستخدم عنده صلاحية فتح وردية؟
  final bool canOpen;

  const ShiftSetup({
    required this.branchId,
    required this.branchNameAr,
    required this.branchNameEn,
    required this.terminals,
    this.suggestedFloat = 0,
    this.canOpen = true,
  });

  String branchName(String languageCode) =>
      languageCode == 'ar' ? branchNameAr : branchNameEn;

  @override
  List<Object?> get props => [
    branchId,
    branchNameAr,
    branchNameEn,
    terminals,
    suggestedFloat,
    canOpen,
  ];
}
