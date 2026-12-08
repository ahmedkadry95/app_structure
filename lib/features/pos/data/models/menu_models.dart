import '../../domain/entities/category.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/modifier.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/shift.dart';
import '../../domain/entities/tender.dart';

/// JSON → Entity للبيانات الوهمية بس. ردود السيرفر الحقيقي في
/// `remote_models.dart`.
typedef Json = Map<String, dynamic>;

Json _map(Object? e) => (e as Map).cast<String, dynamic>();

List<T> _list<T>(Object? v, T Function(Json) f) =>
    ((v as List<dynamic>?) ?? const []).map((e) => f(_map(e))).toList();

/// السيرفر بيبعت جنيه؛ إحنا بنشتغل بالقرش.
int _piasters(Object? v) => (((v as num?) ?? 0) * 100).round();

class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.icon,
  });

  factory CategoryModel.fromJson(Json json) => CategoryModel(
    id: json['id'].toString(),
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    icon: (json['icon'] as String?) ?? 'restaurant',
  );
}

class ModifierGroupModel extends ModifierGroup {
  const ModifierGroupModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.options,
    super.defaultOptionId,
  });

  factory ModifierGroupModel.fromJson(Json json) => ModifierGroupModel(
    id: json['id'].toString(),
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    defaultOptionId: json['default']?.toString(),
    options: _list(
      json['options'],
      (o) => ModifierOption(
        id: o['id'].toString(),
        nameAr: o['nameAr'] as String,
        nameEn: o['nameEn'] as String,
        price: _piasters(o['price']),
      ),
    ),
  );
}

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.categoryId,
    required super.nameAr,
    required super.nameEn,
    required super.price,
    super.code,
    super.modifierGroups,
  });

  factory ProductModel.fromJson(Json json, Map<String, ModifierGroup> groups) =>
      ProductModel(
        id: json['id'].toString(),
        categoryId: json['categoryId'].toString(),
        nameAr: json['nameAr'] as String,
        nameEn: json['nameEn'] as String,
        code: (json['code'] as String?) ?? '',
        price: _piasters(json['price']),
        modifierGroups: [
          for (final id in (json['groups'] as List<dynamic>?) ?? const [])
            if (groups[id.toString()] != null) groups[id.toString()]!,
        ],
      );
}

class TenderModel extends Tender {
  const TenderModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.icon,
    super.isCash,
  });

  factory TenderModel.fromJson(Json json) => TenderModel(
    id: json['id'].toString(),
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    icon: (json['icon'] as String?) ?? 'payments',
    isCash: (json['isCash'] as bool?) ?? false,
  );
}

class MenuModel extends Menu {
  const MenuModel({
    required super.categories,
    required super.products,
    super.tenders,
    super.shift,
  });

  factory MenuModel.fromJson(Json json, {Shift? shift}) {
    final groups = <String, ModifierGroup>{
      for (final g in _list(
        json['modifierGroups'],
        ModifierGroupModel.fromJson,
      ))
        g.id: g,
    };
    return MenuModel(
      categories: _list(json['categories'], CategoryModel.fromJson),
      products: _list(
        json['products'],
        (p) => ProductModel.fromJson(p, groups),
      ),
      tenders: _list(json['tenders'], TenderModel.fromJson),
      shift: shift,
    );
  }
}

class CustomerModel extends Customer {
  const CustomerModel({
    required super.id,
    required super.name,
    required super.phone,
    super.birthday,
    super.anniversary,
    super.address,
    super.notes,
  });

  factory CustomerModel.fromJson(Json json) => CustomerModel(
    id: json['id'].toString(),
    name: json['name'] as String,
    phone: json['phone'] as String,
    birthday: DateTime.tryParse((json['birthday'] as String?) ?? ''),
    anniversary: DateTime.tryParse((json['anniversary'] as String?) ?? ''),
    address: (json['address'] as String?) ?? '',
    notes: (json['notes'] as String?) ?? '',
  );
}
