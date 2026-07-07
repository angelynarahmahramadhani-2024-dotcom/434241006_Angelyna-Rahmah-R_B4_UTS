import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class GetTicketsUseCase {
  final TicketRepository repository;
  GetTicketsUseCase(this.repository);

  Future<List<TicketEntity>> call({int? limit, int? offset}) {
    return repository.getTickets(limit: limit, offset: offset);
  }
}
