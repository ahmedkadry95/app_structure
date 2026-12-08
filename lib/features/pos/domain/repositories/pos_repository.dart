import '../../../../core/network/result.dart';
import '../entities/checkout.dart';
import '../entities/customer.dart';
import '../entities/dining_table.dart';
import '../entities/menu.dart';
import '../entities/order.dart';
import '../entities/shift.dart';

/// العقد اللي الشاشة بتعتمد عليه.
///
/// ليه تنفيذين في `data/`:
/// - `PosRemoteDataSource`: RestaurantSystem2 (`/api/v1/pos/...`).
/// - `MockPosDataSource`: بيانات وهمية (`--dart-define=USE_MOCK=true`).
abstract class PosRepository {
  /// المنيو وطرق الدفع والوردية المفتوحة.
  Future<Result<Menu>> getMenu();

  /// الفرع وأجهزته عشان نفتح وردية.
  Future<Result<ShiftSetup>> getShiftSetup();

  /// [openingFloat] بالقرش.
  Future<Result<Shift>> openShift({
    required String branchId,
    required String terminalId,
    required int openingFloat,
  });

  /// ترابيزات الفرع.
  Future<Result<List<FloorArea>>> getFloor();

  /// بيبعت الطلب للسيرفر (أو يحدّثه) ويرجّع الإجمالي المحسوب هناك.
  /// [voidReason] بيستخدم لو لازم نشيل سطور اتبعتت قبل كده.
  Future<Result<Checkout>> checkout(Order order, {String? voidReason});

  /// بيسجل الدفعات ويقفل الطلب. [order] لازم يكون اتعمله [checkout].
  Future<Result<PlacedOrder>> placeOrder(Order order);

  /// بيلغي طلب اتبعت للسيرفر ومادفعش (لو الكاشير مسحه).
  Future<Result<void>> cancelCheckout(Checkout checkout, {String? voidReason});

  Future<Result<List<Customer>>> searchCustomers(String query);

  Future<Result<Customer>> addCustomer(Customer customer);
}
