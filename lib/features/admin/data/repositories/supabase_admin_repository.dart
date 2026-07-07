import '../../../../core/services/supabase_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/admin_repository.dart';

class SupabaseAdminRepository implements AdminRepository {
  @override
  Future<List<UserEntity>> getAllUsers() {
    return SupabaseService.getAllUsers();
  }

  @override
  Future<bool> updateUserRole(String userId, String newRole) {
    return SupabaseService.updateUserRole(userId, newRole);
  }

  @override
  Future<bool> toggleUserActive(String userId, bool isActive) {
    return SupabaseService.toggleUserActive(userId, isActive);
  }
}
