import 'package:bloc/bloc.dart';

import '../../domain/entities/company.dart';
import '../../domain/usecases/forget_company_usecase.dart';
import '../../domain/usecases/set_company_usecase.dart';
import 'company_state.dart';

/// كود الشركة على الجهاز: أول شاشة بتسجله، وشاشة الدخول بتعرضه وتغيّره.
/// الراوتر بيتنقل لوحده لما يتحفظ أو يتمسح (بيسمع لـ `CompanyStore`).
class CompanyCubit extends Cubit<CompanyState> {
  final SetCompanyUseCase setCompanyUseCase;
  final ForgetCompanyUseCase forgetCompanyUseCase;

  CompanyCubit({
    required this.setCompanyUseCase,
    required this.forgetCompanyUseCase,
  }) : super(const CompanyInitial());

  Company? get saved => setCompanyUseCase.savedCompany;

  Future<void> check(String code) async {
    emit(const CompanyChecking());
    final result = await setCompanyUseCase(code);
    if (isClosed) return;
    emit(result.when(success: CompanySaved.new, failure: CompanyError.new));
  }

  Future<void> forget() async {
    await forgetCompanyUseCase();
    if (!isClosed) emit(const CompanyInitial());
  }
}
