import '../../domain/entities/ticket_stats.dart';

abstract class DashboardRepository {
  Future<TicketStats> getStats({String? userId, String? role});
}
