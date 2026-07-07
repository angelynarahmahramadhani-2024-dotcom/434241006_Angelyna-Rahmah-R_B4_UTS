import '../repositories/auth_repository.dart';

class ResetPasswordUseCase {
  final AuthRepository repository;
  ResetPasswordUseCase(this.repository);

  Future<bool> call(String email) {
    return repository.resetPassword(email);
  }
}
