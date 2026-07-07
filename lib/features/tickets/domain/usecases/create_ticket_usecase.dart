import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

class CreateTicketUseCase {
  final TicketRepository repository;
  CreateTicketUseCase(this.repository);

  Future<TicketEntity?> call({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String reporterId,
    required String reporterName,
    List<String> attachmentUrls = const [],
  }) {
    return repository.createTicket(
      title: title,
      description: description,
      category: category,
      priority: priority,
      reporterId: reporterId,
      reporterName: reporterName,
      attachmentUrls: attachmentUrls,
    );
  }
}
