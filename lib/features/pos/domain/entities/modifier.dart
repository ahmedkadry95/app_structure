import 'package:equatable/equatable.dart';

/// اختيار واحد جوّه مجموعة إضافات (زي "حار" أو "كوب ورق 12 أونز").
class ModifierOption extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;

  /// الفرق في السعر بالقرش (ممكن يبقى صفر).
  final int price;

  const ModifierOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.price = 0,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameAr, nameEn, price];
}

/// مجموعة إضافات بيختار منها الكاشير اختيار واحد (زي "حرارة الحليب").
class ModifierGroup extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;
  final List<ModifierOption> options;
  final String? defaultOptionId;

  /// لازم يختار حاجة (min ≥ 1 على السيرفر)؟
  final bool required;

  const ModifierGroup({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.options,
    this.defaultOptionId,
    this.required = false,
  });

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// الافتراضي، ولو المجموعة إجبارية ومفيش افتراضي: أول اختيار.
  ModifierOption? get defaultOption =>
      options.where((o) => o.id == defaultOptionId).firstOrNull ??
      (required ? options.firstOrNull : null);

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameEn,
    options,
    defaultOptionId,
    required,
  ];
}
