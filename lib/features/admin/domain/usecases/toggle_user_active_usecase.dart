import '../repositories/admin_repository.dart';

class ToggleUserActiveUseCase {
  final AdminRepository repository;
  ToggleUserActiveUseCase(this.repository);

  Future<bool> call(String userId, bool isActive) {
    return repository.toggleUserActive(userId, isActive);
  }
}
