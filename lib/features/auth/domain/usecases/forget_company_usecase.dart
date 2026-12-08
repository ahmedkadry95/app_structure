import '../repositories/auth_repository.dart';

/// "تغيير الكود" في شاشة الدخول.
class ForgetCompanyUseCase {
  final AuthRepository repository;
  ForgetCompanyUseCase(this.repository);

  Future<void> call() => repository.forgetCompany();
}
