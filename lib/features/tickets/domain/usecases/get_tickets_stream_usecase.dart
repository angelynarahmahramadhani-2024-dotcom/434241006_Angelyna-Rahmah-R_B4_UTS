import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class GetTicketsStreamUseCase {
  final TicketRepository repository;
  GetTicketsStreamUseCase(this.repository);

  Stream<List<TicketEntity>> call() {
    return repository.getTicketsStream();
  }
}
