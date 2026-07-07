import '../../../auth/domain/entities/user_entity.dart';
import '../repositories/ticket_repository.dart';

class GetHelpdeskUsersUseCase {
  final TicketRepository repository;
  GetHelpdeskUsersUseCase(this.repository);

  Future<List<UserEntity>> call() {
    return repository.getHelpdeskUsers();
  }
}
