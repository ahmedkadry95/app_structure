import '../../../../core/network/result.dart';
import '../../../../core/network/result_extension.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/shift.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/mock_pos_data_source.dart';

/// [PosRepository] على البيانات الوهمية (`--dart-define=USE_MOCK=true`).
class PosRepositoryImpl implements PosRepository {
  final MockPosDataSource source;

  PosRepositoryImpl(this.source);

  @override
  Future<Result<Menu>> getMenu() => source.getMenu().toResult();

  @override
  Future<Result<ShiftSetup>> getShiftSetup() =>
      source.getShiftSetup().toResult();

  @override
  Future<Result<Shift>> openShift({
    required String branchId,
    required String terminalId,
    required int openingFloat,
  }) => source.openShift(terminalId).toResult();

  @override
  Future<Result<List<FloorArea>>> getFloor() => source.getFloor().toResult();

  @override
  Future<Result<Checkout>> checkout(Order order, {String? voidReason}) =>
      source.checkout(order).toResult();

  @override
  Future<Result<PlacedOrder>> placeOrder(Order order) => source
      .placeOrder(order)
      .then(
        (number) => PlacedOrder(
          number: number,
          order: order,
          // الكاش الزيادة بس هو اللي بيرجع باقي
          change: order.remaining < 0 ? -order.remaining : 0,
          paidAt: DateTime.now(),
        ),
      )
      .toResult();

  @override
  Future<Result<void>> cancelCheckout(
    Checkout checkout, {
    String? voidReason,
  }) => Future<void>.value().toResult();

  @override
  Future<Result<List<Customer>>> searchCustomers(String query) =>
      source.searchCustomers(query).toResult();

  @override
  Future<Result<Customer>> addCustomer(Customer customer) =>
      source.addCustomer(customer).toResult();
}
