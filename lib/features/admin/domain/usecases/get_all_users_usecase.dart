import '../../../auth/domain/entities/user_entity.dart';
import '../repositories/admin_repository.dart';

class GetAllUsersUseCase {
  final AdminRepository repository;
  GetAllUsersUseCase(this.repository);

  Future<List<UserEntity>> call() {
    return repository.getAllUsers();
  }
}
