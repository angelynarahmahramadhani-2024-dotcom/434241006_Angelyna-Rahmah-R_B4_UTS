import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;
  GetNotificationsUseCase(this.repository);

  Future<List<NotificationEntity>> call(String userId, {int? limit, int? offset}) {
    return repository.getNotifications(userId, limit: limit, offset: offset);
  }
}
