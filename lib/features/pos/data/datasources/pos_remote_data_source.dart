import 'package:dio/dio.dart';

import '../../../../core/network/api_error.dart';
import '../models/remote_models.dart';

/// ريكوستات RestaurantSystem2 للكاشير — بترجّع JSON (`data` من الـ envelope).
/// مفيش try/catch هنا عمداً — الـ exceptions بتتمسك في `.toResult()`.
class PosRemoteDataSource {
  final Dio dio;

  PosRemoteDataSource(this.dio);

  Future<Json> _get(String path, [Map<String, dynamic>? query]) async {
    final res = await dio.get<dynamic>(path, queryParameters: query);
    return asJson(unwrapData(res.data));
  }

  Future<Json> _send(String method, String path, Object body) async {
    final res = await dio.request<dynamic>(
      path,
      data: body,
      options: Options(method: method),
    );
    return asJson(unwrapData(res.data));
  }

  Future<Json> _post(String path, Object body) => _send('POST', path, body);

  Future<Json> _put(String path, Object body) => _send('PUT', path, body);

  // المنيو والوردية والصالة

  Future<Json> getMenu() => _get('/pos/menu');

  Future<Json> getShifts() => _get('/shifts', {'status': 'open'});

  Future<Json> openShift({
    required int branchId,
    required int terminalId,
    required double openingFloat,
  }) => _post('/shifts', {
    'branchId': branchId,
    'terminalId': terminalId,
    'openingFloat': openingFloat,
  });

  Future<Json> getFloor() => _get('/pos/floor');

  // الطلب (CheckDto في كل رد)

  Future<Json> openCheck({required String orderType, int? tableId}) => _post(
    '/pos/checks',
    {'orderType': orderType, 'diningTableId': ?tableId, 'guests': 1},
  );

  Future<Json> getCheck(String id) => _get('/pos/checks/$id');

  Future<Json> updateCheck(
    String id, {
    required String orderType,
    required int rowVersion,
    int? customerId,
    int? deliveryAddressId,
    double deliveryFee = 0,
  }) => _put('/pos/checks/$id', {
    'orderType': orderType,
    'customerId': customerId,
    'deliveryAddressId': deliveryAddressId,
    'deliveryFee': deliveryFee,
    'guests': 1,
    'rowVersion': rowVersion,
  });

  Future<Json> assignTable(String id, int tableId, int rowVersion) => _put(
    '/pos/checks/$id/table',
    {'diningTableId': tableId, 'rowVersion': rowVersion},
  );

  Future<Json> addLine(
    String checkId, {
    required int productId,
    required int qty,
    required List<int> modifierIds,
    required int rowVersion,
    String? note,
  }) => _post('/pos/checks/$checkId/lines', {
    'productId': productId,
    'qty': qty,
    'modifiers': [
      for (final id in modifierIds) {'modifierId': id, 'qty': 1},
    ],
    'components': const <Object>[],
    if (note != null && note.isNotEmpty) 'note': note,
    'rowVersion': rowVersion,
  });

  Future<Json> voidLine(
    String checkId,
    String lineId, {
    required String reasonCode,
    required int rowVersion,
  }) => _post('/pos/checks/$checkId/lines/$lineId/void', {
    'reasonCode': reasonCode,
    'rowVersion': rowVersion,
  });

  Future<Json> voidCheck(
    String id, {
    required String reasonCode,
    required int rowVersion,
  }) => _post('/pos/checks/$id/void', {
    'reasonCode': reasonCode,
    'rowVersion': rowVersion,
  });

  Future<Json> closeEmpty(String id, int rowVersion) =>
      _post('/pos/checks/$id/close-empty', {'rowVersion': rowVersion});

  // الدفع

  Future<Json> openPayment(String id, int rowVersion) =>
      _post('/pos/checks/$id/pay/open', {'rowVersion': rowVersion});

  Future<Json> addPayment(
    String id, {
    required int tenderTypeId,
    required double amount,
    required int rowVersion,
    String? cardNetwork,
    String? reference,
  }) => _post('/pos/checks/$id/payments', {
    'tenderTypeId': tenderTypeId,
    'amount': amount,
    'cardNetwork': ?cardNetwork,
    'reference': ?reference,
    'rowVersion': rowVersion,
  });

  Future<Json> removePayment(String id, String paymentId, int rowVersion) =>
      _post('/pos/checks/$id/payments/$paymentId/remove', {
        'rowVersion': rowVersion,
      });

  // العملاء

  Future<Json> searchCustomers(String query) =>
      _get('/customers', {if (query.trim().isNotEmpty) 'search': query.trim()});

  Future<Json> getCustomer(String id) => _get('/customers/$id');

  Future<Json> saveCustomer(Json body) => _post('/customers', body);
}
