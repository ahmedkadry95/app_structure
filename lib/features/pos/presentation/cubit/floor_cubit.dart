import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/usecases/shift_usecases.dart';

class FloorState extends Equatable {
  final List<FloorArea> areas;
  final bool loading;
  final Failure? failure;

  const FloorState({this.areas = const [], this.loading = false, this.failure});

  @override
  List<Object?> get props => [areas, loading, failure];
}

/// ترابيزات الفرع (اختيار ترابيزة لطلب الصالة).
class FloorCubit extends Cubit<FloorState> {
  final GetFloorUseCase getFloorUseCase;

  FloorCubit({required this.getFloorUseCase}) : super(const FloorState());

  Future<void> load() async {
    emit(FloorState(areas: state.areas, loading: true));
    final result = await getFloorUseCase();
    if (isClosed) return;
    emit(
      result.when(
        success: (areas) => FloorState(areas: areas),
        failure: (f) => FloorState(areas: state.areas, failure: f),
      ),
    );
  }
}
