import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class GetTicketByIdUseCase {
  final TicketRepository repository;
  GetTicketByIdUseCase(this.repository);

  Future<TicketEntity?> call(int id) {
    return repository.getTicketById(id);
  }
}
