import '../../../../core/network/result.dart';
import '../entities/customer.dart';
import '../repositories/pos_repository.dart';

class SearchCustomersUseCase {
  final PosRepository repository;
  SearchCustomersUseCase(this.repository);

  Future<Result<List<Customer>>> call(String query) =>
      repository.searchCustomers(query);
}

class AddCustomerUseCase {
  final PosRepository repository;
  AddCustomerUseCase(this.repository);

  Future<Result<Customer>> call(Customer customer) =>
      repository.addCustomer(customer);
}
