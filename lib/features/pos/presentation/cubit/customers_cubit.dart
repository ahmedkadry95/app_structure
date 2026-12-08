import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
import '../../domain/entities/customer.dart';
import '../../domain/usecases/customer_usecases.dart';

class CustomersState extends Equatable {
  final List<Customer> results;
  final bool loading;
  final Failure? failure;

  const CustomersState({
    this.results = const [],
    this.loading = false,
    this.failure,
  });

  @override
  List<Object?> get props => [results, loading, failure];
}

class CustomersCubit extends Cubit<CustomersState> {
  final SearchCustomersUseCase searchUseCase;
  final AddCustomerUseCase addUseCase;

  CustomersCubit({required this.searchUseCase, required this.addUseCase})
    : super(const CustomersState());

  Future<void> search(String query) async {
    emit(CustomersState(results: state.results, loading: true));
    final result = await searchUseCase(query);
    if (isClosed) return;
    emit(
      result.when(
        success: (list) => CustomersState(results: list),
        failure: (f) => CustomersState(results: state.results, failure: f),
      ),
    );
  }

  /// بيرجّع العميل بعد ما اتحفظ، أو null لو فشل.
  Future<Customer?> add(Customer customer) async {
    final result = await addUseCase(customer);
    return result.dataOrNull;
  }
}
