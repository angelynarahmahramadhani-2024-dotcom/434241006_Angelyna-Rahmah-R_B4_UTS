import '../repositories/notification_repository.dart';

class MarkNotificationReadUseCase {
  final NotificationRepository repository;
  MarkNotificationReadUseCase(this.repository);

  Future<void> call(int notifId) {
    return repository.markNotificationRead(notifId);
  }
}
