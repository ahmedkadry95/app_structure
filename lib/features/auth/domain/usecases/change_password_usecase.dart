import '../../../../core/network/result.dart';
import '../entities/session.dart';
import '../repositories/auth_repository.dart';

class ChangePasswordUseCase {
  final AuthRepository repository;
  ChangePasswordUseCase(this.repository);

  Future<Result<Session>> call({
    required String currentPassword,
    required String newPassword,
  }) => repository.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );
}
