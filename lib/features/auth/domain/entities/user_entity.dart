import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String role; // 'admin', 'helpdesk', 'user'
  final String? avatarUrl;
  final bool isActive;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.isActive = true,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isHelpdesk => role == 'helpdesk';
  bool get isUser => role == 'user';
  bool get isStaff => isAdmin || isHelpdesk;

  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'Administrator';
      case 'helpdesk':
        return 'Helpdesk';
      case 'user':
        return 'Pengguna';
      default:
        return role;
    }
  }

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName[0].toUpperCase();
  }

  @override
  List<Object?> get props => [id, username, fullName, email, role, avatarUrl, isActive, createdAt];
}
