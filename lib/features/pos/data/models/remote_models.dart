import '../../domain/entities/category.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/modifier.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/shift.dart';
import '../../domain/entities/tender.dart';

/// تحويل ردود RestaurantSystem2 للـ entities.
///
/// السيرفر بيبعت الفلوس decimal بالجنيه؛ إحنا بنشتغل بالقرش.
typedef Json = Map<String, dynamic>;

Json asJson(Object? e) => (e as Map).cast<String, dynamic>();

List<Json> asList(Object? v) => [
  for (final e in (v as List<dynamic>?) ?? const []) asJson(e),
];

int piasters(Object? v) => (((v as num?) ?? 0) * 100).round();

/// جنيه بالـ decimal للسيرفر.
double pounds(int piasters) => piasters / 100;

String _s(Object? v) => v?.toString() ?? '';

String _orFallback(String value, String fallback) =>
    value.isEmpty ? fallback : value;

/// `TouchMenuDto` → [Menu].
class RemoteMenu {
  const RemoteMenu._();

  static Menu fromJson(Json json) {
    final categories = asList(json['categories']);
    // الشاشة بتعرض الأقسام الرئيسية بس — القسم الفرعي بيتضم لأبوه.
    final parentOf = {
      for (final c in categories) _s(c['id']): _s(c['parentId']),
    };
    String root(String id) {
      var current = id;
      for (var i = 0; i < 10; i++) {
        final parent = parentOf[current] ?? '';
        if (parent.isEmpty || !parentOf.containsKey(parent)) return current;
        current = parent;
      }
      return current;
    }

    final sortedRoots =
        categories.where((c) => root(_s(c['id'])) == _s(c['id'])).toList()
          ..sort(
            (a, b) => ((a['displayOrder'] as num?) ?? 0).compareTo(
              (b['displayOrder'] as num?) ?? 0,
            ),
          );

    final products =
        asList(json['products'])
            .where((p) => p['available'] != false && p['blocked'] != true)
            .toList()
          ..sort(
            (a, b) => ((a['displayOrder'] as num?) ?? 0).compareTo(
              (b['displayOrder'] as num?) ?? 0,
            ),
          );

    final shiftJson = json['shift'];
    final voidReasons = asList(
      json['reasons'] is Map ? (json['reasons'] as Map)['void'] : null,
    );

    return Menu(
      categories: [
        for (final c in sortedRoots)
          Category(
            id: _s(c['id']),
            nameAr: _orFallback(_s(c['nameAr']), _s(c['nameEn'])),
            nameEn: _orFallback(_s(c['nameEn']), _s(c['nameAr'])),
            icon: _guessCategoryIcon(_s(c['nameEn'])),
            colorHex: c['colorHex'] as String?,
          ),
      ],
      products: [
        for (final p in products) _product(p, root(_s(p['categoryId']))),
      ],
      tenders: [for (final t in asList(json['tenders'])) _tender(t)],
      cardNetworks: [
        for (final n in (json['cardNetworks'] as List<dynamic>?) ?? const [])
          n.toString(),
      ],
      shift: shiftJson is Map ? RemoteShift.fromRow(asJson(shiftJson)) : null,
      voidReason: voidReasons.isEmpty ? null : _s(voidReasons.first['code']),
    );
  }

  static Product _product(Json p, String categoryId) => Product(
    id: _s(p['id']),
    categoryId: categoryId,
    nameAr: _orFallback(_s(p['nameAr']), _s(p['nameEn'])),
    nameEn: _orFallback(_s(p['nameEn']), _s(p['nameAr'])),
    code: _s(p['code']),
    price: piasters(p['price']),
    modifierGroups: [
      for (final g in asList(p['groups']))
        if (asList(g['options']).any((o) => o['available'] != false))
          ModifierGroup(
            id: _s(g['id']),
            nameAr: _orFallback(_s(g['nameAr']), _s(g['nameEn'])),
            nameEn: _orFallback(_s(g['nameEn']), _s(g['nameAr'])),
            required: ((g['min'] as num?) ?? 0) > 0,
            defaultOptionId: asList(g['options'])
                .where((o) => o['isDefault'] == true)
                .map((o) => _s(o['id']))
                .firstOrNull,
            options: [
              for (final o in asList(g['options']))
                if (o['available'] != false)
                  ModifierOption(
                    id: _s(o['id']),
                    nameAr: _orFallback(_s(o['nameAr']), _s(o['nameEn'])),
                    nameEn: _orFallback(_s(o['nameEn']), _s(o['nameAr'])),
                    price: piasters(o['price']),
                  ),
            ],
          ),
    ],
  );

  static Tender _tender(Json t) {
    final code = _s(t['code']).toLowerCase();
    final isCash = t['isCash'] == true;
    return Tender(
      id: _s(t['id']),
      nameAr: _orFallback(_s(t['nameAr']), _s(t['nameEn'])),
      nameEn: _orFallback(_s(t['nameEn']), _s(t['nameAr'])),
      icon: isCash
          ? 'cash'
          : code.contains('meeza')
          ? 'meeza'
          : code.contains('insta')
          ? 'instapay'
          : code.contains('wallet') || code.contains('vodafone')
          ? 'wallet'
          : t['needsCardNetwork'] == true || code.contains('card')
          ? 'card'
          : code,
      isCash: isCash,
      needsCardNetwork: t['needsCardNetwork'] == true,
      needsReference: t['needsReference'] == true,
    );
  }

  /// السيرفر مابيبعتش أيقونة للقسم — بنخمّن من الاسم الإنجليزي.
  static String _guessCategoryIcon(String nameEn) {
    final n = nameEn.toLowerCase();
    bool has(List<String> words) => words.any(n.contains);
    if (has(['coffee', 'espresso', 'hot'])) return 'coffee';
    if (has(['juice', 'drink', 'cold', 'beverage', 'tea', 'smoothie'])) {
      return 'local_drink';
    }
    if (has(['breakfast', 'egg'])) return 'egg';
    if (has(['sandwich', 'burger', 'wrap'])) return 'lunch_dining';
    if (has(['dessert', 'sweet', 'cake', 'pastr'])) return 'cake';
    if (has(['snack', 'side', 'appetizer', 'starter'])) return 'snacks';
    if (has(['bean', 'retail', 'shop'])) return 'beans';
    return 'restaurant';
  }
}

class RemoteShift {
  const RemoteShift._();

  /// `ShiftRowDto` → [Shift].
  static Shift fromRow(Json json) => Shift(
    id: _s(json['id']),
    number: _s(json['shiftNo']),
    terminalNameAr: _s(json['terminalNameAr']),
    terminalNameEn: _s(json['terminalNameEn']),
    cashier: _s(json['cashier']),
    openedAt: DateTime.tryParse(_s(json['openedAt'])),
  );

  /// `ShiftPageDto` → إعداد فتح الوردية لفرع المستخدم.
  static ShiftSetup setupFrom(Json page, {int? branchId}) {
    final branches = asList(page['branches']);
    if (branches.isEmpty) {
      throw const FormatException('مفيش فروع متاحة لفتح وردية');
    }
    final branch =
        branches
            .where((b) => (b['id'] as num?)?.toInt() == branchId)
            .firstOrNull ??
        branches.first;
    return ShiftSetup(
      branchId: _s(branch['id']),
      branchNameAr: _s(branch['nameAr']),
      branchNameEn: _s(branch['nameEn']),
      suggestedFloat: piasters(branch['suggestedFloat']),
      canOpen: page['canOpen'] != false,
      terminals: [
        for (final t in asList(branch['terminals']))
          Terminal(
            id: _s(t['id']),
            code: _s(t['code']),
            nameAr: _orFallback(_s(t['nameAr']), _s(t['nameEn'])),
            nameEn: _orFallback(_s(t['nameEn']), _s(t['nameAr'])),
          ),
      ],
    );
  }
}

class RemoteFloor {
  const RemoteFloor._();

  /// `FloorDto` → مناطق وترابيزات.
  static List<FloorArea> fromJson(Json json) => [
    for (final a in asList(json['areas']))
      FloorArea(
        code: _s(a['code']),
        nameAr: _orFallback(_s(a['nameAr']), _s(a['nameEn'])),
        nameEn: _orFallback(_s(a['nameEn']), _s(a['nameAr'])),
        tables: [
          for (final t in asList(a['tables']))
            DiningTable(
              id: _s(t['id']),
              number: _s(t['tableNo']),
              seats: (t['seats'] as num?)?.toInt() ?? 0,
              status: _status(_s(t['status'])),
              checkNo: t['checkNo'] as String?,
            ),
        ],
      ),
  ];

  static TableStatus _status(String s) => switch (s.toLowerCase()) {
    'available' || 'free' || 'vacant' || '' => TableStatus.available,
    'reserved' => TableStatus.reserved,
    'blocked' || 'out_of_service' || 'disabled' => TableStatus.blocked,
    _ => TableStatus.occupied,
  };
}

class RemoteCheck {
  const RemoteCheck._();

  /// `CheckDto` → [Checkout].
  static Checkout fromJson(Json json) {
    final totals = json['totals'] is Map
        ? asJson(json['totals'])
        : <String, dynamic>{};
    final total = piasters(totals['total']);
    return Checkout(
      checkId: _s(json['id']),
      checkNo: _s(json['checkNo']),
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 0,
      subtotal: piasters(totals['itemsNet'] ?? totals['sub']),
      service: piasters(totals['serviceCharge']),
      vat: piasters(totals['vat']),
      deliveryFee: piasters(totals['deliveryFee']),
      total: total,
      cashTotal: totals['cashTotal'] == null
          ? total
          : piasters(totals['cashTotal']),
      lineIds: [
        for (final l in asList(json['lines']))
          if (_isLive(_s(l['state']))) _s(l['id']),
      ],
    );
  }

  static bool _isLive(String state) {
    final s = state.toLowerCase();
    return !s.contains('void') && !s.contains('cancel');
  }

  static String orderType(OrderType type) => switch (type) {
    OrderType.dineIn => 'dine_in',
    OrderType.takeaway => 'takeaway',
    OrderType.delivery => 'delivery',
  };

  /// `pay` جوّه `CheckDto` بعد الدفع.
  static ({bool settled, String? invoiceNo, int change}) payState(Json json) {
    final pay = json['pay'] is Map ? asJson(json['pay']) : <String, dynamic>{};
    final payments = asList(pay['payments']);
    return (
      settled: pay['settled'] == true,
      invoiceNo: pay['invoiceNo'] as String?,
      change: payments.fold(0, (sum, p) => sum + piasters(p['change'])),
    );
  }
}

class RemoteCustomer {
  const RemoteCustomer._();

  /// `CustomerRowDto` / `CustomerDto` / `TmCustomerDto` → [Customer].
  static Customer fromJson(Json json) {
    final addresses = asList(json['addresses']);
    final nameAr = _s(json['nameAr']);
    return Customer(
      id: _s(json['id']),
      name: nameAr.isNotEmpty ? nameAr : _s(json['nameEn']),
      phone: localPhone(_s(json['phone'])),
      birthday: DateTime.tryParse(_s(json['birthDate'])),
      notes: _s(json['notes']),
      address: addresses.isEmpty ? '' : addressText(addresses.first),
      addressId: addresses.isEmpty ? null : _s(addresses.first['id']),
    );
  }

  static String addressText(Json a) => [
    a['street'],
    a['buildingNo'],
    a['district'],
    a['city'],
    a['landmark'],
  ].map(_s).where((s) => s.isNotEmpty).join('، ');

  /// "+201012345678" أو "01012345678" → "1012345678".
  static String localPhone(String phone) {
    var p = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (p.startsWith('20') && p.length == 12) p = p.substring(2);
    if (p.startsWith('0')) p = p.substring(1);
    return p;
  }

  /// [Customer] → `SaveCustomerCommand`.
  static Json toSave(Customer c) => {
    'id': 0,
    'rowVersion': 0,
    'nameEn': c.name,
    'nameAr': c.name,
    'phone': '0${c.phone}',
    if (c.birthday != null)
      'birthDate':
          '${c.birthday!.year.toString().padLeft(4, '0')}-'
          '${c.birthday!.month.toString().padLeft(2, '0')}-'
          '${c.birthday!.day.toString().padLeft(2, '0')}',
    if (c.notes.isNotEmpty) 'notes': c.notes,
    'marketingOptIn': false,
    'addresses': [
      if (c.address.isNotEmpty) {'id': 0, 'label': 'Home', 'street': c.address},
    ],
  };
}
