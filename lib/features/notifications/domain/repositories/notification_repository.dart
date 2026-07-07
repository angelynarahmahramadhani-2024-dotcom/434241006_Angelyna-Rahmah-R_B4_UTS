import '../../domain/entities/notification_entity.dart';

abstract class NotificationRepository {
  Stream<List<NotificationEntity>> getNotificationsStream(String userId);
  Future<List<NotificationEntity>> getNotifications(String userId, {int? limit, int? offset});
  Future<void> markNotificationRead(int notifId);
  Future<void> markAllNotificationsRead(String userId);
}
