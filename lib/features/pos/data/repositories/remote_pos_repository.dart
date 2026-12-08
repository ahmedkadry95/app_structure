import '../../../../core/network/result.dart';
import '../../../../core/network/result_extension.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/entities/menu.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/shift.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/pos_remote_data_source.dart';
import '../models/remote_models.dart';

/// [PosRepository] على RestaurantSystem2.
///
/// الطلب بيتبني على الجهاز، ولما الكاشير يدوس "الدفع" بيتبعت للسيرفر
/// ([checkout]): يتفتح check، يتحدد النوع والعميل والترابيزة، وتتضاف
/// السطور. السيرفر بيرجّع الإجمالي الحقيقي (خدمة وضريبة الفرع).
/// بعدها [placeOrder] بيفتح شاشة الدفع على السيرفر (وده بيبعت للمطبخ)
/// ويسجل الدفعات؛ لما المدفوع يغطي الإجمالي السيرفر بيقفل الطلب ويطلع
/// رقم فاتورة.
class RemotePosRepository implements PosRepository {
  final PosRemoteDataSource remote;

  /// int للـ ids (السيرفر long).
  final int? Function() branchId;

  RemotePosRepository(this.remote, {int? Function()? branchId})
    : branchId = branchId ?? (() => null);

  /// رسوم الدليفري الافتراضية للفرع (من المنيو).
  double _deliveryFee = 0;

  static int _id(String id) => int.parse(id);

  @override
  Future<Result<Menu>> getMenu() => remote.getMenu().then((json) {
    _deliveryFee = ((json['defaultDeliveryFee'] as num?) ?? 0).toDouble();
    return RemoteMenu.fromJson(json);
  }).toResult();

  @override
  Future<Result<ShiftSetup>> getShiftSetup() => remote
      .getShifts()
      .then((page) => RemoteShift.setupFrom(page, branchId: branchId()))
      .toResult();

  @override
  Future<Result<Shift>> openShift({
    required String branchId,
    required String terminalId,
    required int openingFloat,
  }) => remote
      .openShift(
        branchId: _id(branchId),
        terminalId: _id(terminalId),
        openingFloat: pounds(openingFloat),
      )
      .then((dto) => RemoteShift.fromRow(asJson(dto['header'])))
      .toResult();

  @override
  Future<Result<List<FloorArea>>> getFloor() =>
      remote.getFloor().then(RemoteFloor.fromJson).toResult();

  @override
  Future<Result<Checkout>> checkout(Order order, {String? voidReason}) =>
      _checkout(order, voidReason).toResult();

  Future<Checkout> _checkout(Order order, String? voidReason) async {
    final type = RemoteCheck.orderType(order.type);
    final table = order.type == OrderType.dineIn ? order.table : null;
    var check = order.checkout == null
        ? await remote.openCheck(
            orderType: type,
            tableId: table == null ? null : _id(table.id),
          )
        : await remote.getCheck(order.checkout!.checkId);
    final id = check['id'].toString();
    int version() => (check['rowVersion'] as num).toInt();

    // الكاشير رجع عدّل بعد "الدفع": نشيل السطور القديمة ونبعت الجديدة.
    for (final lineId in RemoteCheck.fromJson(check).lineIds) {
      check = await remote.voidLine(
        id,
        lineId,
        reasonCode: voidReason ?? 'OTHER',
        rowVersion: version(),
      );
    }

    final customer = order.customer;
    var addressId = customer?.addressId;
    if (order.type == OrderType.delivery &&
        customer != null &&
        addressId == null) {
      final full = RemoteCustomer.fromJson(
        await remote.getCustomer(customer.id),
      );
      addressId = full.addressId;
    }
    check = await remote.updateCheck(
      id,
      orderType: type,
      rowVersion: version(),
      customerId: customer == null ? null : _id(customer.id),
      deliveryAddressId: order.type == OrderType.delivery && addressId != null
          ? _id(addressId)
          : null,
      deliveryFee: order.type == OrderType.delivery ? _deliveryFee : 0,
    );

    if (table != null && check['diningTableId']?.toString() != table.id) {
      check = await remote.assignTable(id, _id(table.id), version());
    }

    for (final line in order.lines) {
      check = await remote.addLine(
        id,
        productId: _id(line.product.id),
        qty: line.quantity,
        modifierIds: [for (final o in line.options.values) _id(o.id)],
        note: line.notes,
        rowVersion: version(),
      );
    }
    return RemoteCheck.fromJson(check);
  }

  @override
  Future<Result<PlacedOrder>> placeOrder(Order order) =>
      _placeOrder(order).toResult();

  Future<PlacedOrder> _placeOrder(Order order) async {
    final checkout = order.checkout;
    if (checkout == null || !order.synced) {
      throw StateError('الطلب لازم يتبعت للسيرفر قبل الدفع');
    }
    final id = checkout.checkId;
    var check = await remote.openPayment(id, checkout.rowVersion);
    int version() => (check['rowVersion'] as num).toInt();

    // محاولة سابقة فشلت في النص؟ نشيل دفعاتها عشان مانكررش.
    final pay = check['pay'] is Map
        ? asJson(check['pay'])
        : const <String, dynamic>{};
    for (final p in asList(pay['payments'])) {
      check = await remote.removePayment(id, p['id'].toString(), version());
    }

    for (final p in order.payments) {
      check = await remote.addPayment(
        id,
        tenderTypeId: _id(p.tenderId),
        amount: pounds(p.amount),
        cardNetwork: p.cardNetwork,
        reference: p.reference,
        rowVersion: version(),
      );
    }

    final state = RemoteCheck.payState(check);
    if (!state.settled) {
      throw StateError('السيرفر ماقفلش الطلب — المدفوع أقل من الإجمالي');
    }
    return PlacedOrder(
      number: state.invoiceNo ?? checkout.checkNo,
      order: order,
      change: state.change,
      paidAt: DateTime.now(),
    );
  }

  @override
  Future<Result<void>> cancelCheckout(
    Checkout checkout, {
    String? voidReason,
  }) => () async {
    final check = await remote.getCheck(checkout.checkId);
    final version = (check['rowVersion'] as num).toInt();
    if (RemoteCheck.fromJson(check).lineIds.isEmpty) {
      await remote.closeEmpty(checkout.checkId, version);
    } else {
      await remote.voidCheck(
        checkout.checkId,
        reasonCode: voidReason ?? 'OTHER',
        rowVersion: version,
      );
    }
  }().toResult();

  @override
  Future<Result<List<Customer>>> searchCustomers(String query) => remote
      .searchCustomers(query)
      .then(
        (page) => asList(page['rows']).map(RemoteCustomer.fromJson).toList(),
      )
      .toResult();

  @override
  Future<Result<Customer>> addCustomer(Customer customer) => remote
      .saveCustomer(RemoteCustomer.toSave(customer))
      .then(RemoteCustomer.fromJson)
      .toResult();
}
