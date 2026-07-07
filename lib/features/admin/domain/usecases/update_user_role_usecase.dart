import '../repositories/admin_repository.dart';

class UpdateUserRoleUseCase {
  final AdminRepository repository;
  UpdateUserRoleUseCase(this.repository);

  Future<bool> call(String userId, String newRole) {
    return repository.updateUserRole(userId, newRole);
  }
}
