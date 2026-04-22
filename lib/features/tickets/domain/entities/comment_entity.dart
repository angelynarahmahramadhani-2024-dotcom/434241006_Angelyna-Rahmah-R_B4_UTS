import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final int id;
  final int ticketId;
  final String authorId;
  final String authorName;
  final String? authorRole;
  final String body;
  final String? attachmentUrl;
  final DateTime createdAt;

  const CommentEntity({
    required this.id,
    required this.ticketId,
    required this.authorId,
    required this.authorName,
    this.authorRole,
    required this.body,
    this.attachmentUrl,
    required this.createdAt,
  });

  String get authorInitials {
    final parts = authorName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return authorName[0].toUpperCase();
  }

  @override
  List<Object?> get props => [id, ticketId, authorId, body, createdAt];
}
