import '../../domain/entities/order.dart';
import '../models/menu_models.dart';

/// بيانات وهمية محلية — بتمثّل نفس الشكل اللي هيرجع من السيرفر.
///
/// لما الـ API يجهز: `PosRemoteDataSource` بنفس الدوال، بيستخدم
/// `sl<ApiClient>().dio`، ونبدّل التسجيل في `injection.dart`.
class MockPosDataSource {
  /// تأخير بسيط عشان حالة التحميل تبان زي الحقيقة.
  final Duration latency;

  MockPosDataSource({this.latency = const Duration(milliseconds: 350)});

  int _nextOrderNumber = 1001;

  Future<MenuModel> getMenu() async {
    await Future<void>.delayed(latency);
    return MenuModel.fromJson(_menuJson);
  }

  Future<String> placeOrder({
    required Order order,
    required PaymentMethod method,
  }) async {
    await Future<void>.delayed(latency);
    return '${_nextOrderNumber++}';
  }

  static const Map<String, dynamic> _menuJson = {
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
    ],
    'products': [
      {
        'id': 101,
        'categoryId': 1,
        'nameAr': 'إسبريسو',
        'nameEn': 'Espresso',
        'price': 45,
      },
      {
        'id': 102,
        'categoryId': 1,
        'nameAr': 'دبل إسبريسو',
        'nameEn': 'Double espresso',
        'price': 60,
      },
      {
        'id': 103,
        'categoryId': 1,
        'nameAr': 'كابتشينو',
        'nameEn': 'Cappuccino',
        'price': 70,
      },
      {
        'id': 104,
        'categoryId': 1,
        'nameAr': 'لاتيه',
        'nameEn': 'Latte',
        'price': 75,
      },
      {
        'id': 105,
        'categoryId': 1,
        'nameAr': 'فلات وايت',
        'nameEn': 'Flat white',
        'price': 80,
      },
      {
        'id': 106,
        'categoryId': 1,
        'nameAr': 'قهوة تركي',
        'nameEn': 'Turkish coffee',
        'price': 40,
      },
      {
        'id': 107,
        'categoryId': 1,
        'nameAr': 'شاي بالنعناع',
        'nameEn': 'Mint tea',
        'price': 30,
      },
      {
        'id': 108,
        'categoryId': 1,
        'nameAr': 'هوت شوكليت',
        'nameEn': 'Hot chocolate',
        'price': 85,
      },
      {
        'id': 109,
        'categoryId': 1,
        'nameAr': 'سحلب',
        'nameEn': 'Sahlab',
        'price': 65,
      },
      {
        'id': 201,
        'categoryId': 2,
        'nameAr': 'آيس لاتيه',
        'nameEn': 'Iced latte',
        'price': 85,
      },
      {
        'id': 202,
        'categoryId': 2,
        'nameAr': 'عصير مانجا',
        'nameEn': 'Mango juice',
        'price': 70,
      },
      {
        'id': 203,
        'categoryId': 2,
        'nameAr': 'عصير برتقال',
        'nameEn': 'Orange juice',
        'price': 60,
      },
      {
        'id': 204,
        'categoryId': 2,
        'nameAr': 'ليمون بالنعناع',
        'nameEn': 'Lemon mint',
        'price': 55,
      },
      {
        'id': 205,
        'categoryId': 2,
        'nameAr': 'سموذي فراولة',
        'nameEn': 'Strawberry smoothie',
        'price': 90,
      },
      {
        'id': 206,
        'categoryId': 2,
        'nameAr': 'مياه معدنية',
        'nameEn': 'Mineral water',
        'price': 15,
      },
      {
        'id': 301,
        'categoryId': 3,
        'nameAr': 'فول بالزيت',
        'nameEn': 'Foul with oil',
        'price': 55,
      },
      {
        'id': 302,
        'categoryId': 3,
        'nameAr': 'طعمية',
        'nameEn': 'Falafel plate',
        'price': 45,
      },
      {
        'id': 303,
        'categoryId': 3,
        'nameAr': 'أومليت بالجبنة',
        'nameEn': 'Cheese omelette',
        'price': 80,
      },
      {
        'id': 304,
        'categoryId': 3,
        'nameAr': 'شكشوكة',
        'nameEn': 'Shakshuka',
        'price': 85,
      },
      {
        'id': 305,
        'categoryId': 3,
        'nameAr': 'فطار مصري',
        'nameEn': 'Egyptian breakfast',
        'price': 140,
      },
      {
        'id': 401,
        'categoryId': 4,
        'nameAr': 'شاورما فراخ',
        'nameEn': 'Chicken shawarma',
        'price': 110,
      },
      {
        'id': 402,
        'categoryId': 4,
        'nameAr': 'برجر لحمة',
        'nameEn': 'Beef burger',
        'price': 165,
      },
      {
        'id': 403,
        'categoryId': 4,
        'nameAr': 'كلوب سندوتش',
        'nameEn': 'Club sandwich',
        'price': 135,
      },
      {
        'id': 404,
        'categoryId': 4,
        'nameAr': 'حلومي مشوي',
        'nameEn': 'Grilled halloumi',
        'price': 120,
      },
      {
        'id': 501,
        'categoryId': 5,
        'nameAr': 'كشري',
        'nameEn': 'Koshari',
        'price': 75,
      },
      {
        'id': 502,
        'categoryId': 5,
        'nameAr': 'فراخ مشوية',
        'nameEn': 'Grilled chicken',
        'price': 220,
      },
      {
        'id': 503,
        'categoryId': 5,
        'nameAr': 'كفتة',
        'nameEn': 'Kofta',
        'price': 240,
      },
      {
        'id': 504,
        'categoryId': 5,
        'nameAr': 'مكرونة بشاميل',
        'nameEn': 'Béchamel pasta',
        'price': 130,
      },
      {
        'id': 505,
        'categoryId': 5,
        'nameAr': 'ملوخية بالأرز',
        'nameEn': 'Molokhia & rice',
        'price': 95,
      },
      {
        'id': 601,
        'categoryId': 6,
        'nameAr': 'أم علي',
        'nameEn': 'Om Ali',
        'price': 70,
      },
      {
        'id': 602,
        'categoryId': 6,
        'nameAr': 'رز بلبن',
        'nameEn': 'Rice pudding',
        'price': 45,
      },
      {
        'id': 603,
        'categoryId': 6,
        'nameAr': 'تشيز كيك',
        'nameEn': 'Cheesecake',
        'price': 95,
      },
      {
        'id': 604,
        'categoryId': 6,
        'nameAr': 'كنافة بالقشطة',
        'nameEn': 'Kunafa',
        'price': 85,
      },
      {
        'id': 605,
        'categoryId': 6,
        'nameAr': 'براونيز',
        'nameEn': 'Brownie',
        'price': 65,
      },
    ],
  };
}
