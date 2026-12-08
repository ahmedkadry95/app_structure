import 'package:equatable/equatable.dart';

/// طريقة دفع (كاش، كارت، ميزة، إنستاباي…). القائمة جاية من السيرفر.
class Tender extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;

  /// اسم أيقونة — الشاشة بتحوّله لـ IconData.
  final String icon;

  /// الكاش بس اللي ينفع يتدفع بأكتر من المطلوب ويرجع باقي.
  final bool isCash;

  /// لازم نختار شبكة الكارت (فيزا، ماستركارد…).
  final bool needsCardNetwork;

  /// لازم رقم مرجعي (رقم العملية).
  final bool needsReference;

  const Tender({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    this.isCash = false,
    this.needsCardNetwork = false,
    this.needsReference = false,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameEn,
    icon,
    isCash,
    needsCardNetwork,
    needsReference,
  ];
}
