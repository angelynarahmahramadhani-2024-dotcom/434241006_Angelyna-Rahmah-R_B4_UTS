import 'package:equatable/equatable.dart';

class TicketLog extends Equatable {
  final int id;
  final int ticketId;
  final String actorId;
  final String actorName;
  final String action; // 'created', 'status_changed', 'assigned', 'commented'
  final String? oldValue;
  final String? newValue;
  final DateTime createdAt;

  const TicketLog({
    required this.id,
    required this.ticketId,
    required this.actorId,
    required this.actorName,
    required this.action,
    this.oldValue,
    this.newValue,
    required this.createdAt,
  });

  String get actionLabel {
    switch (action) {
      case 'created':
        return 'membuat tiket';
      case 'status_changed':
        return 'mengubah status dari $oldValue menjadi $newValue';
      case 'assigned':
        return 'menugaskan ke $newValue';
      case 'commented':
        return 'menambahkan komentar';
      default:
        return action;
    }
  }

  @override
  List<Object?> get props => [id, ticketId, actorId, action, createdAt];
}
