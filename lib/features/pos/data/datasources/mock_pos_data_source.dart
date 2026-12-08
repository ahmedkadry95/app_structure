import '../../domain/entities/checkout.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/shift.dart';
import '../models/menu_models.dart';

/// بيانات وهمية محلية — بتمثّل نفس الشكل اللي هيرجع من السيرفر.
///
/// بيشتغل لما التطبيق يتبني بـ `--dart-define=USE_MOCK=true` وفي التستات.
class MockPosDataSource {
  /// تأخير بسيط عشان حالة التحميل تبان زي الحقيقة.
  final Duration latency;

  MockPosDataSource({
    this.latency = const Duration(milliseconds: 350),
    bool shiftOpen = true,
  }) : _shift = shiftOpen ? _openShift('t1') : null;

  Shift? _shift;
  int _checkSeq = 500;

  static Shift _openShift(String terminalId) => Shift(
    id: 's-$terminalId',
    number: 'SH-0001',
    terminalNameAr: terminalId == 't1' ? 'كاشير 1' : 'كاشير 2',
    terminalNameEn: terminalId == 't1' ? 'Till 1' : 'Till 2',
    cashier: 'Demo',
    openedAt: DateTime(2026, 12, 8, 9),
  );

  Future<ShiftSetup> getShiftSetup() async {
    await Future<void>.delayed(latency);
    return const ShiftSetup(
      branchId: '1',
      branchNameAr: 'الفرع الرئيسي',
      branchNameEn: 'Main branch',
      suggestedFloat: 50000,
      terminals: [
        Terminal(id: 't1', code: 'T1', nameAr: 'كاشير 1', nameEn: 'Till 1'),
        Terminal(id: 't2', code: 'T2', nameAr: 'كاشير 2', nameEn: 'Till 2'),
      ],
    );
  }

  Future<Shift> openShift(String terminalId) async {
    await Future<void>.delayed(latency);
    return _shift = _openShift(terminalId);
  }

  Future<List<FloorArea>> getFloor() async {
    await Future<void>.delayed(latency);
    DiningTable t(int n, int seats, [TableStatus s = TableStatus.available]) =>
        DiningTable(id: '$n', number: '$n', seats: seats, status: s);
    return [
      FloorArea(
        code: 'IN',
        nameAr: 'الصالة',
        nameEn: 'Indoor',
        tables: [
          t(1, 2),
          t(2, 4),
          t(3, 4, TableStatus.occupied),
          t(4, 6),
          t(5, 2),
          t(6, 4),
        ],
      ),
      FloorArea(
        code: 'OUT',
        nameAr: 'التراس',
        nameEn: 'Terrace',
        tables: [t(11, 4), t(12, 4, TableStatus.reserved), t(13, 8)],
      ),
    ];
  }

  /// "السيرفر" بيحسب بنفس النسب المحلية.
  Future<Checkout> checkout(Order order) async {
    await Future<void>.delayed(latency);
    return Checkout(
      checkId: order.checkout?.checkId ?? '${_checkSeq++}',
      checkNo: '${order.number}',
      rowVersion: (order.checkout?.rowVersion ?? 0) + 1,
      subtotal: order.subtotal,
      service: order.service,
      vat: order.vat,
      total: order.total,
    );
  }

  int _customerSeq = 3;

  final List<Customer> _customers = [
    CustomerModel.fromJson(const {
      'id': 1,
      'name': 'سارة محمود',
      'phone': '1012345678',
      'birthday': '1994-03-12',
    }),
    CustomerModel.fromJson(const {
      'id': 2,
      'name': 'Omar Hassan',
      'phone': '1123456789',
      'address': 'التجمع الخامس، شارع التسعين',
    }),
  ];

  Future<MenuModel> getMenu() async {
    await Future<void>.delayed(latency);
    return MenuModel.fromJson(_menuJson, shift: _shift);
  }

  /// بيرجّع رقم الطلب النهائي من "السيرفر".
  Future<String> placeOrder(Order order) async {
    await Future<void>.delayed(latency);
    return '${order.number}';
  }

  Future<List<Customer>> searchCustomers(String query) async {
    await Future<void>.delayed(latency ~/ 2);
    return _customers.where((c) => c.matches(query)).toList();
  }

  Future<Customer> addCustomer(Customer c) async {
    await Future<void>.delayed(latency);
    final saved = CustomerModel(
      id: '${_customerSeq++}',
      name: c.name,
      phone: c.phone,
      birthday: c.birthday,
      anniversary: c.anniversary,
      address: c.address,
      notes: c.notes,
    );
    _customers.add(saved);
    return saved;
  }

  static Map<String, dynamic> _opt(
    String id,
    String ar,
    String en, [
    num price = 0,
  ]) => {'id': id, 'nameAr': ar, 'nameEn': en, 'price': price};

  static Map<String, dynamic> _p(
    int id,
    int cat,
    String code,
    String ar,
    String en,
    num price, [
    List<String> groups = const [],
  ]) => {
    'id': id,
    'categoryId': cat,
    'code': code,
    'nameAr': ar,
    'nameEn': en,
    'price': price,
    'groups': groups,
  };

  static final Map<String, dynamic> _menuJson = {
    'tenders': [
      {
        'id': 'cash',
        'nameAr': 'نقدي',
        'nameEn': 'Cash',
        'icon': 'cash',
        'isCash': true,
      },
      {
        'id': 'card',
        'nameAr': 'بطاقة بنكية',
        'nameEn': 'Bank card',
        'icon': 'card',
      },
      {'id': 'meeza', 'nameAr': 'ميزة', 'nameEn': 'Meeza', 'icon': 'meeza'},
      {
        'id': 'instapay',
        'nameAr': 'إنستاباي',
        'nameEn': 'InstaPay',
        'icon': 'instapay',
      },
      {
        'id': 'wallet',
        'nameAr': 'محفظة موبايل',
        'nameEn': 'Mobile wallet',
        'icon': 'wallet',
      },
    ],
    'modifierGroups': [
      {
        'id': 'temp',
        'nameAr': 'حرارة المشروب',
        'nameEn': 'Temperature',
        'default': 'warm',
        'options': [
          _opt('warm', 'جاهز للشرب', 'Ready to drink'),
          _opt('hot', 'حار', 'Hot'),
          _opt('extra-hot', 'حار جداً', 'Extra hot'),
        ],
      },
      {
        'id': 'milk',
        'nameAr': 'نوع الحليب',
        'nameEn': 'Milk',
        'default': 'full',
        'options': [
          _opt('full', 'كامل الدسم', 'Whole'),
          _opt('skim', 'خالي الدسم', 'Skimmed'),
          _opt('oat', 'شوفان', 'Oat', 15),
          _opt('almond', 'لوز', 'Almond', 20),
        ],
      },
      {
        'id': 'cup',
        'nameAr': 'الكوب',
        'nameEn': 'Cup',
        'default': 'paper-8',
        'options': [
          _opt('paper-8', 'كوب ورق 8 أونز', 'Paper cup 8oz'),
          _opt('paper-12', 'كوب ورق 12 أونز', 'Paper cup 12oz', 10),
          _opt('glass', 'كوب زجاج', 'Glass'),
        ],
      },
      {
        'id': 'size',
        'nameAr': 'الحجم',
        'nameEn': 'Size',
        'default': 'm',
        'options': [
          _opt('s', 'صغير', 'Small'),
          _opt('m', 'وسط', 'Medium', 10),
          _opt('l', 'كبير', 'Large', 20),
        ],
      },
      {
        'id': 'ice',
        'nameAr': 'التلج',
        'nameEn': 'Ice',
        'default': 'normal',
        'options': [
          _opt('none', 'من غير تلج', 'No ice'),
          _opt('light', 'تلج خفيف', 'Light ice'),
          _opt('normal', 'عادي', 'Regular'),
        ],
      },
      {
        'id': 'sugar',
        'nameAr': 'السكر',
        'nameEn': 'Sugar',
        'default': 'medium',
        'options': [
          _opt('none', 'سادة', 'No sugar'),
          _opt('light', 'ع الريحة', 'Light'),
          _opt('medium', 'مظبوط', 'Medium'),
          _opt('sweet', 'زيادة', 'Sweet'),
        ],
      },
      {
        'id': 'bread',
        'nameAr': 'العيش',
        'nameEn': 'Bread',
        'default': 'baladi',
        'options': [
          _opt('baladi', 'عيش بلدي', 'Baladi bread'),
          _opt('fino', 'عيش فينو', 'Fino bread'),
          _opt('brioche', 'بريوش', 'Brioche', 15),
        ],
      },
      {
        'id': 'side',
        'nameAr': 'الطبق الجانبي',
        'nameEn': 'Side',
        'default': 'fries',
        'options': [
          _opt('fries', 'بطاطس', 'Fries'),
          _opt('salad', 'سلطة', 'Salad'),
          _opt('rice', 'أرز', 'Rice'),
        ],
      },
    ],
    'categories': [
      {
        'id': 1,
        'nameAr': 'مشروبات ساخنة',
        'nameEn': 'Hot drinks',
        'icon': 'coffee',
      },
      {
        'id': 2,
        'nameAr': 'مشروبات باردة',
        'nameEn': 'Cold drinks',
        'icon': 'local_drink',
      },
      {'id': 3, 'nameAr': 'فطار', 'nameEn': 'Breakfast', 'icon': 'egg'},
      {
        'id': 4,
        'nameAr': 'سندوتشات',
        'nameEn': 'Sandwiches',
        'icon': 'lunch_dining',
      },
      {
        'id': 5,
        'nameAr': 'أطباق رئيسية',
        'nameEn': 'Mains',
        'icon': 'restaurant',
      },
      {'id': 6, 'nameAr': 'حلويات', 'nameEn': 'Desserts', 'icon': 'cake'},
      {'id': 7, 'nameAr': 'سناكس', 'nameEn': 'Snacks', 'icon': 'snacks'},
      {
        'id': 8,
        'nameAr': 'بن ومنتجات',
        'nameEn': 'Beans & merch',
        'icon': 'beans',
      },
    ],
    'products': [
      _p(101, 1, 'HOT101', 'إسبريسو', 'Espresso', 45, ['cup']),
      _p(102, 1, 'HOT102', 'دبل إسبريسو', 'Double espresso', 60, ['cup']),
      _p(103, 1, 'HOT103', 'كابتشينو', 'Cappuccino', 70, [
        'temp',
        'milk',
        'cup',
      ]),
      _p(104, 1, 'HOT104', 'لاتيه', 'Latte', 75, ['temp', 'milk', 'cup']),
      _p(105, 1, 'HOT105', 'فلات وايت', 'Flat white', 80, [
        'temp',
        'milk',
        'cup',
      ]),
      _p(106, 1, 'HOT106', 'قهوة تركي', 'Turkish coffee', 40, ['sugar']),
      _p(107, 1, 'HOT107', 'شاي بالنعناع', 'Mint tea', 30, ['sugar']),
      _p(108, 1, 'HOT108', 'هوت شوكليت', 'Hot chocolate', 85, ['temp', 'milk']),
      _p(109, 1, 'HOT109', 'سحلب', 'Sahlab', 65),
      _p(201, 2, 'CLD201', 'آيس لاتيه', 'Iced latte', 85, [
        'size',
        'milk',
        'ice',
      ]),
      _p(202, 2, 'CLD202', 'عصير مانجا', 'Mango juice', 70, ['size', 'ice']),
      _p(203, 2, 'CLD203', 'عصير برتقال', 'Orange juice', 60, ['size', 'ice']),
      _p(204, 2, 'CLD204', 'ليمون بالنعناع', 'Lemon mint', 55, [
        'size',
        'ice',
        'sugar',
      ]),
      _p(205, 2, 'CLD205', 'سموذي فراولة', 'Strawberry smoothie', 90, ['size']),
      _p(206, 2, 'CLD206', 'مياه معدنية', 'Mineral water', 15),
      _p(301, 3, 'BRK301', 'فول بالزيت', 'Foul with oil', 55, ['bread']),
      _p(302, 3, 'BRK302', 'طعمية', 'Falafel plate', 45, ['bread']),
      _p(303, 3, 'BRK303', 'أومليت بالجبنة', 'Cheese omelette', 80),
      _p(304, 3, 'BRK304', 'شكشوكة', 'Shakshuka', 85, ['bread']),
      _p(305, 3, 'BRK305', 'فطار مصري', 'Egyptian breakfast', 140),
      _p(401, 4, 'SND401', 'شاورما فراخ', 'Chicken shawarma', 110, ['bread']),
      _p(402, 4, 'SND402', 'برجر لحمة', 'Beef burger', 165, ['side']),
      _p(403, 4, 'SND403', 'كلوب سندوتش', 'Club sandwich', 135, ['side']),
      _p(404, 4, 'SND404', 'حلومي مشوي', 'Grilled halloumi', 120, ['bread']),
      _p(501, 5, 'MN501', 'كشري', 'Koshari', 75),
      _p(502, 5, 'MN502', 'فراخ مشوية', 'Grilled chicken', 220, ['side']),
      _p(503, 5, 'MN503', 'كفتة', 'Kofta', 240, ['side']),
      _p(504, 5, 'MN504', 'مكرونة بشاميل', 'Béchamel pasta', 130),
      _p(505, 5, 'MN505', 'ملوخية بالأرز', 'Molokhia & rice', 95),
      _p(601, 6, 'DS601', 'أم علي', 'Om Ali', 70),
      _p(602, 6, 'DS602', 'رز بلبن', 'Rice pudding', 45),
      _p(603, 6, 'DS603', 'تشيز كيك', 'Cheesecake', 95),
      _p(604, 6, 'DS604', 'كنافة بالقشطة', 'Kunafa', 85),
      _p(605, 6, 'DS605', 'براونيز', 'Brownie', 65),
      _p(701, 7, 'SN701', 'بطاطس ودجز', 'Potato wedges', 55),
      _p(702, 7, 'SN702', 'كرواسون زبدة', 'Butter croissant', 45),
      _p(703, 7, 'SN703', 'كوكيز شوكولاتة', 'Chocolate cookie', 35),
      _p(801, 8, 'BN801', 'بن محوّج ربع كيلو', 'Spiced coffee 250g', 180),
      _p(802, 8, 'BN802', 'بن إسبريسو ربع كيلو', 'Espresso beans 250g', 260),
      _p(803, 8, 'BN803', 'كوباية حرارية', 'Travel mug', 320),
    ],
  };
}
