import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/notifications/domain/entities/notification_entity.dart';
import '../../features/notifications/domain/usecases/get_notifications_stream_usecase.dart';
import '../../features/notifications/data/repositories/supabase_notification_repository.dart';

class InAppNotificationWrapper extends StatefulWidget {
  final Widget child;
  const InAppNotificationWrapper({super.key, required this.child});

  @override
  State<InAppNotificationWrapper> createState() => _InAppNotificationWrapperState();
}

class _InAppNotificationWrapperState extends State<InAppNotificationWrapper> with SingleTickerProviderStateMixin {
  StreamSubscription<List<NotificationEntity>>? _subscription;
  final GetNotificationsStreamUseCase _streamUseCase = GetNotificationsStreamUseCase(SupabaseNotificationRepository());
  
  // Track seen notification IDs to prevent showing historical notifications on startup
  final Set<int> _seenNotificationIds = {};
  bool _isFirstEmit = true;

  // Active notification data for banner
  NotificationEntity? _currentNotification;
  
  // Animation controller for the banner
  late AnimationController _animController;
  late Animation<Offset> _offsetAnimation;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: const Offset(0, 0.05),
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateSubscription();
  }

  void _updateSubscription() {
    final authState = context.watch<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      if (_subscription == null) {
        _subscription = _streamUseCase.call(authState.user.id).listen((notifications) {
          _handleNotifications(notifications);
        });
      }
    } else {
      _subscription?.cancel();
      _subscription = null;
      _seenNotificationIds.clear();
      _isFirstEmit = true;
      _hideBanner();
    }
  }

  void _handleNotifications(List<NotificationEntity> notifications) {
    if (notifications.isEmpty) return;

    if (_isFirstEmit) {
      // Mark all existing notifications as seen on startup/login
      for (final n in notifications) {
        _seenNotificationIds.add(n.id);
      }
      _isFirstEmit = false;
      return;
    }

    // Find the first unread notification that we haven't seen in this session
    NotificationEntity? newNotif;
    for (final n in notifications) {
      if (!n.isRead && !_seenNotificationIds.contains(n.id)) {
        newNotif = n;
        break;
      }
    }

    // Mark all currently received notifications as seen
    for (final n in notifications) {
      _seenNotificationIds.add(n.id);
    }

    if (newNotif != null) {
      _showBanner(newNotif);
    }
  }

  void _showBanner(NotificationEntity notification) {
    _dismissTimer?.cancel();
    setState(() {
      _currentNotification = notification;
    });
    _animController.forward();

    // Auto-dismiss after 4 seconds
    _dismissTimer = Timer(const Duration(seconds: 4), () {
      _hideBanner();
    });
  }

  void _hideBanner() {
    _dismissTimer?.cancel();
    if (mounted) {
      _animController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _currentNotification = null;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _animController.dispose();
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      children: [
        widget.child,
        if (_currentNotification != null)
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SlideTransition(
                position: _offsetAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Material(
                    color: Colors.transparent,
                    child: GestureDetector(
                      onTap: () {
                        final ticketId = _currentNotification?.ticketId;
                        _hideBanner();
                        if (ticketId != null) {
                          // Navigate to ticket detail screen
                          context.push('/ticket/$ticketId');
                        }
                      },
                      onVerticalDragUpdate: (details) {
                        // Dismiss on swipe up
                        if (details.primaryDelta! < -1) {
                          _hideBanner();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade900.withValues(alpha: 0.9) 
                              : Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.primary.withValues(alpha: 0.2),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 20,
                              spreadRadius: 2,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.notifications_active_rounded,
                                color: theme.colorScheme.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Text contents
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentNotification!.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _currentNotification!.body,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            // Dismiss indicator/button
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: _hideBanner,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
