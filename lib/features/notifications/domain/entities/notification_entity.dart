import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  final int id;
  final String userId;
  final String title;
  final String body;
  final int? ticketId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.ticketId,
    required this.isRead,
    required this.createdAt,
  });

  NotificationEntity copyWith({bool? isRead}) {
    return NotificationEntity(
      id: id,
      userId: userId,
      title: title,
      body: body,
      ticketId: ticketId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, title, body, ticketId, isRead, createdAt];
}
