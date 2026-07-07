import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetNotificationsStreamUseCase {
  final NotificationRepository repository;
  GetNotificationsStreamUseCase(this.repository);

  Stream<List<NotificationEntity>> call(String userId) {
    return repository.getNotificationsStream(userId);
  }
}
