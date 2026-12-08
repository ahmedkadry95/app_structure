import '../../../../core/network/result.dart';
import '../entities/company.dart';
import '../repositories/auth_repository.dart';

/// أول شاشة: بيتأكد من كود الشركة ويحفظه على الجهاز.
class SetCompanyUseCase {
  final AuthRepository repository;
  SetCompanyUseCase(this.repository);

  Company? get savedCompany => repository.savedCompany;

  Future<Result<Company>> call(String code) =>
      repository.setCompany(code.trim().toUpperCase());
}
