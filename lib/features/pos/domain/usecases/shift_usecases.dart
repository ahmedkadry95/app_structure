import '../../../../core/network/result.dart';
import '../entities/dining_table.dart';
import '../entities/shift.dart';
import '../repositories/pos_repository.dart';

class GetShiftSetupUseCase {
  final PosRepository repository;
  GetShiftSetupUseCase(this.repository);

  Future<Result<ShiftSetup>> call() => repository.getShiftSetup();
}

class OpenShiftUseCase {
  final PosRepository repository;
  OpenShiftUseCase(this.repository);

  Future<Result<Shift>> call({
    required String branchId,
    required String terminalId,
    required int openingFloat,
  }) => repository.openShift(
    branchId: branchId,
    terminalId: terminalId,
    openingFloat: openingFloat,
  );
}

class GetFloorUseCase {
  final PosRepository repository;
  GetFloorUseCase(this.repository);

  Future<Result<List<FloorArea>>> call() => repository.getFloor();
}
