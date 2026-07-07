import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/usecases/get_all_users_usecase.dart';
import '../../domain/usecases/update_user_role_usecase.dart';
import '../../domain/usecases/toggle_user_active_usecase.dart';
import '../../data/repositories/supabase_admin_repository.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/domain/entities/user_entity.dart';

class AdminUsersScreen extends StatefulWidget {
  final GetAllUsersUseCase getAllUsersUseCase;
  final UpdateUserRoleUseCase updateUserRoleUseCase;
  final ToggleUserActiveUseCase toggleUserActiveUseCase;

  AdminUsersScreen({
    super.key,
    GetAllUsersUseCase? getAllUsersUseCase,
    UpdateUserRoleUseCase? updateUserRoleUseCase,
    ToggleUserActiveUseCase? toggleUserActiveUseCase,
  })  : getAllUsersUseCase = getAllUsersUseCase ?? GetAllUsersUseCase(SupabaseAdminRepository()),
        updateUserRoleUseCase = updateUserRoleUseCase ?? UpdateUserRoleUseCase(SupabaseAdminRepository()),
        toggleUserActiveUseCase = toggleUserActiveUseCase ?? ToggleUserActiveUseCase(SupabaseAdminRepository());

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<UserEntity> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await widget.getAllUsersUseCase.call();
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  void _showEditRoleDialog(UserEntity user) {
    String selectedRole = user.role;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text('Ubah Role: ${user.fullName}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: ['user', 'helpdesk', 'admin'].map((role) {
                  return RadioListTile<String>(
                    title: Text(_roleLabel(role)),
                    subtitle: Text(_roleDesc(role),
                        style: const TextStyle(fontSize: 12)),
                    value: role,
                    groupValue: selectedRole,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setDialogState(() => selectedRole = v!),
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final success = await widget.updateUserRoleUseCase.call(
                        user.id, selectedRole);
                    if (success) {
                      _loadUsers();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Role ${user.fullName} diubah menjadi ${_roleLabel(selectedRole)}'),
                            backgroundColor: AppColors.resolved,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmToggleActive(UserEntity user) {
    final isDeactivating = user.isActive;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isDeactivating ? 'Nonaktifkan User' : 'Aktifkan User'),
        content: Text(isDeactivating
            ? 'Apakah Anda yakin ingin menonaktifkan ${user.fullName}? User tidak akan bisa login.'
            : 'Apakah Anda yakin ingin mengaktifkan kembali ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await widget.toggleUserActiveUseCase.call(
                  user.id, !user.isActive);
              if (success) {
                _loadUsers();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isDeactivating
                          ? '${user.fullName} dinonaktifkan'
                          : '${user.fullName} diaktifkan kembali'),
                      backgroundColor:
                          isDeactivating ? AppColors.critical : AppColors.resolved,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isDeactivating ? AppColors.critical : AppColors.resolved,
            ),
            child: Text(isDeactivating ? 'Nonaktifkan' : 'Aktifkan'),
          ),
        ],
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'helpdesk':
        return 'Helpdesk';
      case 'user':
        return 'Pengguna';
      default:
        return role;
    }
  }

  String _roleDesc(String role) {
    switch (role) {
      case 'admin':
        return 'Kelola semua tiket dan pengguna';
      case 'helpdesk':
        return 'Menangani tiket yang ditugaskan';
      case 'user':
        return 'Membuat dan memantau tiket';
      default:
        return '';
    }
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'admin':
        return AppColors.critical;
      case 'helpdesk':
        return AppColors.inProgress;
      case 'user':
        return AppColors.open;
      default:
        return AppColors.closed;
    }
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'helpdesk':
        return Icons.headset_mic_rounded;
      case 'user':
        return Icons.person_rounded;
      default:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pengguna'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : _users.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_outline_rounded,
                          size: 64, color: theme.colorScheme.outline),
                      const SizedBox(height: 16),
                      Text('Belum ada pengguna',
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadUsers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      return _UserCard(
                        user: user,
                        roleColor: _roleColor(user.role),
                        roleLabel: _roleLabel(user.role),
                        roleIcon: _roleIcon(user.role),
                        onEditRole: () => _showEditRoleDialog(user),
                        onToggleActive: () => _confirmToggleActive(user),
                      )
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: 50 * index))
                          .slideX(begin: 0.05);
                    },
                  ),
                ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserEntity user;
  final Color roleColor;
  final String roleLabel;
  final IconData roleIcon;
  final VoidCallback onEditRole;
  final VoidCallback onToggleActive;

  const _UserCard({
    required this.user,
    required this.roleColor,
    required this.roleLabel,
    required this.roleIcon,
    required this.onEditRole,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: user.isActive
                  ? theme.colorScheme.outline.withValues(alpha: 0.12)
                  : AppColors.critical.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: user.isActive
                      ? roleColor.withValues(alpha: 0.12)
                      : Colors.grey.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      color: user.isActive ? roleColor : Colors.grey,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.fullName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: user.isActive ? null : Colors.grey,
                              decoration: user.isActive
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!user.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.critical.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'NONAKTIF',
                              style: TextStyle(
                                color: AppColors.critical,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Role badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: roleColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(roleIcon, size: 12, color: roleColor),
                          const SizedBox(width: 4),
                          Text(
                            roleLabel,
                            style: TextStyle(
                              color: roleColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Actions
              Column(
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_rounded,
                        size: 20, color: theme.colorScheme.primary),
                    onPressed: onEditRole,
                    tooltip: 'Ubah Role',
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                  IconButton(
                    icon: Icon(
                      user.isActive
                          ? Icons.block_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 20,
                      color: user.isActive ? AppColors.critical : AppColors.resolved,
                    ),
                    onPressed: onToggleActive,
                    tooltip: user.isActive ? 'Nonaktifkan' : 'Aktifkan',
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
