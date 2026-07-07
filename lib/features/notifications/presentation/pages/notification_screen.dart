import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/get_notifications_stream_usecase.dart';
import '../../domain/usecases/mark_notification_read_usecase.dart';
import '../../domain/usecases/mark_all_notifications_read_usecase.dart';
import '../../data/repositories/supabase_notification_repository.dart';

class NotificationScreen extends StatefulWidget {
  final GetNotificationsStreamUseCase getNotificationsStreamUseCase;
  final MarkNotificationReadUseCase markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase;

  NotificationScreen({
    super.key,
    GetNotificationsStreamUseCase? getNotificationsStreamUseCase,
    MarkNotificationReadUseCase? markNotificationReadUseCase,
    MarkAllNotificationsReadUseCase? markAllNotificationsReadUseCase,
  })  : getNotificationsStreamUseCase = getNotificationsStreamUseCase ?? GetNotificationsStreamUseCase(SupabaseNotificationRepository()),
        markNotificationReadUseCase = markNotificationReadUseCase ?? MarkNotificationReadUseCase(SupabaseNotificationRepository()),
        markAllNotificationsReadUseCase = markAllNotificationsReadUseCase ?? MarkAllNotificationsReadUseCase(SupabaseNotificationRepository());

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  void _markAllRead() async {
    final userId = context.read<AuthBloc>().currentUser?.id ?? '';
    await widget.markAllNotificationsReadUseCase.call(userId);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().currentUser?.id ?? '';

    return StreamBuilder<List<NotificationEntity>>(
      stream: widget.getNotificationsStreamUseCase.call(userId),
      builder: (context, snapshot) {
        final theme = Theme.of(context);

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final notifications = snapshot.data ?? [];
        final unreadCount = notifications.where((n) => !n.isRead).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifikasi'),
            centerTitle: true,
            actions: [
              if (unreadCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: _markAllRead,
                      icon: const Icon(Icons.done_all_rounded, size: 14, color: AppColors.primary),
                      label: const Text(
                        'Baca semua',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.brightness == Brightness.dark
                            ? Colors.indigo.shade900.withValues(alpha: 0.4)
                            : Colors.indigo.shade50,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: notifications.isEmpty
              ? Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text(
                          'Tidak ada notifikasi',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Anda akan menerima notifikasi saat ada update tiket',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    return _NotificationTile(
                      notification: notif,
                      onTap: () async {
                        await widget.markNotificationReadUseCase.call(notif.id);
                        if (notif.ticketId != null && context.mounted) {
                          context.push('/ticket/${notif.ticketId}');
                        }
                      },
                    ).animate().fadeIn(delay: Duration(milliseconds: 50 * (index % 20))).slideX(begin: 0.03);
                  },
                ),
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isUnread
        ? (isDark ? Colors.indigo.shade900.withValues(alpha: 0.15) : Colors.indigo.shade50.withValues(alpha: 0.35))
        : (isDark ? theme.colorScheme.surface : Colors.white);

    final borderColor = isUnread
        ? AppColors.primary.withValues(alpha: 0.15)
        : theme.colorScheme.outline.withValues(alpha: 0.08);

    final iconBgColor = isUnread
        ? AppColors.primary.withValues(alpha: 0.12)
        : (isDark ? const Color(0xFF1E293B) : Colors.grey.shade100);

    final iconColor = isUnread
        ? AppColors.primary
        : (isDark ? Colors.grey.shade400 : Colors.grey.shade600);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Container
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    notification.ticketId != null
                        ? Icons.confirmation_number_outlined
                        : Icons.notifications_outlined,
                    size: 20,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.body,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormatter.relative(notification.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
