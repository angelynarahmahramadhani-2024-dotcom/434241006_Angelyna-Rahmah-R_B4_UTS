import '../../../../core/services/supabase_service.dart';
import '../../domain/entities/ticket_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class SupabaseDashboardRepository implements DashboardRepository {
  @override
  Future<TicketStats> getStats({String? userId, String? role}) {
    return SupabaseService.getStats(userId: userId, role: role);
  }
}
