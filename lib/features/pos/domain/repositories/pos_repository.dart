import '../../../../core/network/result.dart';
import '../entities/menu.dart';
import '../entities/order.dart';

/// العقد اللي الشاشة بتعتمد عليه.
///
/// دلوقتي بيتنفذ بـ [MockPosDataSource]. لما الـ API يبقى جاهز، بنعمل
/// `PosRemoteDataSource` بيكلم `GET /api/v1/pos/menu` في RestaurantSystem2
/// ونغيّر التسجيل في `injection.dart` — الشاشة مش هتتغير.
abstract class PosRepository {
  Future<Result<Menu>> getMenu();

  Future<Result<PlacedOrder>> placeOrder({
    required Order order,
    required PaymentMethod method,
    required int tendered,
  });
}
