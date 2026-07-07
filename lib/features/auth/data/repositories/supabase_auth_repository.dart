import '../../../../core/services/supabase_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  @override
  Future<UserEntity?> login(String emailOrUsername, String password) {
    return SupabaseService.login(emailOrUsername, password);
  }

  @override
  Future<UserEntity?> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) {
    return SupabaseService.register(
      fullName: fullName,
      username: username,
      email: email,
      password: password,
    );
  }

  @override
  Future<bool> resetPassword(String email) {
    return SupabaseService.resetPassword(email);
  }

  @override
  Future<void> logout() {
    return SupabaseService.logout();
  }

  @override
  Future<UserEntity?> getCurrentUser() {
    return SupabaseService.getCurrentUser();
  }

  @override
  Future<UserEntity?> getUserProfile(String uid) {
    return SupabaseService.getUserProfile(uid);
  }
}
