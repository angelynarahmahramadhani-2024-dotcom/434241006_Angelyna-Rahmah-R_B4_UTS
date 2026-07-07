import '../../../../core/services/supabase_service.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';

class SupabaseNotificationRepository implements NotificationRepository {
  @override
  Stream<List<NotificationEntity>> getNotificationsStream(String userId) {
    return SupabaseService.getNotificationsStream(userId);
  }

  @override
  Future<List<NotificationEntity>> getNotifications(String userId, {int? limit, int? offset}) {
    return SupabaseService.getNotifications(userId, limit: limit, offset: offset);
  }

  @override
  Future<void> markNotificationRead(int notifId) {
    return SupabaseService.markNotificationRead(notifId);
  }

  @override
  Future<void> markAllNotificationsRead(String userId) {
    return SupabaseService.markAllNotificationsRead(userId);
  }
}
