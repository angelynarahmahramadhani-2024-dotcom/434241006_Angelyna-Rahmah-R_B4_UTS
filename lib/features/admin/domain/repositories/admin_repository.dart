import '../../../auth/domain/entities/user_entity.dart';

abstract class AdminRepository {
  Future<List<UserEntity>> getAllUsers();
  Future<bool> updateUserRole(String userId, String newRole);
  Future<bool> toggleUserActive(String userId, bool isActive);
}
