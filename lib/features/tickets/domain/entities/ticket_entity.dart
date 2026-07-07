import 'package:equatable/equatable.dart';

class TicketEntity extends Equatable {
  final int id;
  final String title;
  final String description;
  final String category;
  final String priority; // 'low', 'medium', 'high', 'critical'
  final String status;   // 'open', 'assigned', 'in_progress', 'closed'
  final String reporterId;
  final String? reporterName;
  final String? assigneeId;
  final String? assigneeName;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TicketEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.reporterId,
    this.reporterName,
    this.assigneeId,
    this.assigneeName,
    this.attachmentUrls = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  String get statusLabel {
    switch (status) {
      case 'open':
        return 'Baru';
      case 'assigned':
        return 'Ditugaskan';
      case 'in_progress':
        return 'Diproses';
      case 'closed':
        return 'Ditutup';
      default:
        return status;
    }
  }

  String get priorityLabel {
    switch (priority) {
      case 'low':
        return 'Rendah';
      case 'medium':
        return 'Sedang';
      case 'high':
        return 'Tinggi';
      case 'critical':
        return 'Kritis';
      default:
        return priority;
    }
  }

  String get categoryLabel {
    switch (category) {
      case 'network':
        return 'Jaringan';
      case 'hardware':
        return 'Perangkat Keras';
      case 'software':
        return 'Perangkat Lunak';
      case 'account':
        return 'Akun';
      case 'general':
        return 'Umum';
      default:
        return category;
    }
  }

  @override
  List<Object?> get props => [id, title, description, category, priority, status, reporterId, assigneeId, createdAt, updatedAt];
}
