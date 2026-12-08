import '../../../../core/network/result.dart';
import '../entities/company.dart';
import '../entities/session.dart';

abstract class AuthRepository {
  /// الشركة اللي الجهاز متسجل لها (أول شاشة)، أو null لو لسه.
  Company? get savedCompany;

  /// فرع المستخدم من آخر دخول (الوردية بتتفتح عليه).
  int? get currentBranchId;

  /// بيسأل السيرفر عن الكود، ولو موجود بيحفظه على الجهاز.
  Future<Result<Company>> setCompany(String code);

  /// "تغيير الكود": بيمسح الشركة المحفوظة فيرجع لأول شاشة.
  Future<void> forgetCompany();

  /// الدخول على الشركة المحفوظة.
  Future<Result<Session>> login({
    required String username,
    required String password,
  });

  /// تغيير كلمة المرور (لازم بعد أول دخول بكلمة مرور مؤقتة).
  Future<Result<Session>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<Session>> getSession();

  Future<void> logout();
}
