import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
import '../../domain/entities/shift.dart';
import '../../domain/usecases/shift_usecases.dart';

class ShiftState extends Equatable {
  final ShiftSetup? setup;
  final bool loading;
  final bool opening;
  final Failure? failure;

  /// اتفتحت؟ الشاشة بتعيد تحميل المنيو.
  final Shift? opened;

  const ShiftState({
    this.setup,
    this.loading = false,
    this.opening = false,
    this.failure,
    this.opened,
  });

  @override
  List<Object?> get props => [setup, loading, opening, failure, opened];
}

/// فتح وردية من الـ iPad: يختار الجهاز ويكتب العهدة.
class ShiftCubit extends Cubit<ShiftState> {
  final GetShiftSetupUseCase getSetupUseCase;
  final OpenShiftUseCase openShiftUseCase;

  ShiftCubit({required this.getSetupUseCase, required this.openShiftUseCase})
    : super(const ShiftState());

  Future<void> load() async {
    emit(const ShiftState(loading: true));
    final result = await getSetupUseCase();
    if (isClosed) return;
    emit(
      result.when(
        success: (setup) => ShiftState(setup: setup),
        failure: (f) => ShiftState(failure: f),
      ),
    );
  }

  /// [openingFloat] بالقرش.
  Future<void> open({
    required String terminalId,
    required int openingFloat,
  }) async {
    final setup = state.setup;
    if (setup == null || state.opening) return;
    emit(ShiftState(setup: setup, opening: true));
    final result = await openShiftUseCase(
      branchId: setup.branchId,
      terminalId: terminalId,
      openingFloat: openingFloat,
    );
    if (isClosed) return;
    emit(
      result.when(
        success: (shift) => ShiftState(setup: setup, opened: shift),
        failure: (f) => ShiftState(setup: setup, failure: f),
      ),
    );
  }
}
