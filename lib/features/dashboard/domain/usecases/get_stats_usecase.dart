import '../entities/ticket_stats.dart';
import '../repositories/dashboard_repository.dart';

class GetStatsUseCase {
  final DashboardRepository repository;
  GetStatsUseCase(this.repository);

  Future<TicketStats> call({String? userId, String? role}) {
    return repository.getStats(userId: userId, role: role);
  }
}
