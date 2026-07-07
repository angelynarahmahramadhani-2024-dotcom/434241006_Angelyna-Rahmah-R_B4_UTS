import '../../domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> login(String emailOrUsername, String password);
  Future<UserEntity?> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  });
  Future<bool> resetPassword(String email);
  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
  Future<UserEntity?> getUserProfile(String uid);
}
