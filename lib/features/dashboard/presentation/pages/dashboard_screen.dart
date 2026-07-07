import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../tickets/domain/entities/ticket_entity.dart';
import '../../domain/entities/ticket_stats.dart';
import '../../../notifications/domain/entities/notification_entity.dart';
import '../../domain/usecases/get_stats_usecase.dart';
import '../../data/repositories/supabase_dashboard_repository.dart';
import '../../../tickets/domain/usecases/get_tickets_usecase.dart';
import '../../../tickets/data/repositories/supabase_ticket_repository.dart';
import '../../../notifications/domain/usecases/get_notifications_stream_usecase.dart';
import '../../../notifications/data/repositories/supabase_notification_repository.dart';

class DashboardScreen extends StatefulWidget {
  final GetStatsUseCase getStatsUseCase;
  final GetTicketsUseCase getTicketsUseCase;
  final GetNotificationsStreamUseCase getNotificationsStreamUseCase;

  DashboardScreen({
    super.key,
    GetStatsUseCase? getStatsUseCase,
    GetTicketsUseCase? getTicketsUseCase,
    GetNotificationsStreamUseCase? getNotificationsStreamUseCase,
  })  : getStatsUseCase = getStatsUseCase ?? GetStatsUseCase(SupabaseDashboardRepository()),
        getTicketsUseCase = getTicketsUseCase ?? GetTicketsUseCase(SupabaseTicketRepository()),
        getNotificationsStreamUseCase = getNotificationsStreamUseCase ?? GetNotificationsStreamUseCase(SupabaseNotificationRepository());

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  TicketStats? _stats;
  List<TicketEntity> _recentTickets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Beri jeda kecil agar header JWT Supabase sinkron setelah proses login
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    
    final user = context.read<AuthBloc>().currentUser;

    // #7: Statistik per-role
    final stats = await widget.getStatsUseCase.call(
      userId: user?.id,
      role: user?.role,
    );

    // Ambil tiket terbaru (filtered by role di server via RLS + query)
    final tickets = await widget.getTicketsUseCase.call();
    List<TicketEntity> filteredTickets = tickets;
    if (user != null) {
      if (user.isUser) {
        filteredTickets = tickets.where((t) => t.reporterId == user.id).toList();
      } else if (user.isHelpdesk) {
        filteredTickets = tickets.where((t) => t.assigneeId == user.id).toList();
      }
    }

    if (mounted) {
      setState(() {
        _stats = stats;
        _recentTickets = filteredTickets.take(5).toList();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.read<AuthBloc>().currentUser;
    final stats = _stats ?? const TicketStats(total: 0, open: 0, assigned: 0, inProgress: 0, closed: 0);
    final recentTickets = _recentTickets;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: LoadingIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                decoration: BoxDecoration(
                  gradient: isDark ? AppColors.darkGradient : AppColors.primaryGradient,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Avatar
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                          ),
                          child: Center(
                            child: Text(
                              user?.initials ?? 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, ${user?.fullName ?? 'User'} 👋',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  user?.roleLabel ?? 'User',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Notification bell
                        StreamBuilder<List<NotificationEntity>>(
                          stream: user != null
                              ? widget.getNotificationsStreamUseCase.call(user.id)
                              : null,
                          builder: (context, snapshot) {
                            final unreadCount = snapshot.hasData
                                ? snapshot.data!.where((n) => !n.isRead).length
                                : 0;

                            return IconButton(
                              onPressed: () => context.push('/notifications'),
                              icon: unreadCount > 0
                                  ? Badge(
                                      label: Text('$unreadCount'),
                                      child: Icon(
                                        Icons.notifications_outlined,
                                        color: Colors.white.withValues(alpha: 0.9),
                                        size: 26,
                                      ),
                                    )
                                  : Icon(
                                      Icons.notifications_outlined,
                                      color: Colors.white.withValues(alpha: 0.9),
                                      size: 26,
                                    ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms),
            ),

            // ── Stats Cards ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  'Ringkasan Tiket',
                  style: theme.textTheme.headlineSmall,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Row 1: 3 cards (Total, Baru, Ditugaskan)
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Total',
                            value: stats.total,
                            icon: Icons.confirmation_number_outlined,
                            color: AppColors.primary,
                            gradient: AppColors.primaryGradient,
                          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            title: 'Baru',
                            value: stats.open,
                            icon: Icons.fiber_new_rounded,
                            color: AppColors.open,
                            gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)]),
                          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            title: 'Ditugaskan',
                            value: stats.assigned,
                            icon: Icons.person_add_alt_1_rounded,
                            color: AppColors.assigned,
                            gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)]),
                          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Row 2: 2 cards centered (Diproses, Ditutup)
                    Row(
                      children: [
                        const Spacer(),
                        Expanded(
                          flex: 2,
                          child: _StatCard(
                            title: 'Diproses',
                            value: stats.inProgress,
                            icon: Icons.autorenew_rounded,
                            color: AppColors.inProgress,
                            gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)]),
                          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: _StatCard(
                            title: 'Ditutup',
                            value: stats.closed,
                            icon: Icons.check_circle_outline_rounded,
                            color: AppColors.closed,
                            gradient: const LinearGradient(colors: [Color(0xFF6B7280), Color(0xFF9CA3AF)]),
                          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Chart ──
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Distribusi Status',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 180,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 36,
                                sections: [
                                  PieChartSectionData(
                                    value: stats.open.toDouble(),
                                    title: '${stats.open}',
                                    color: AppColors.open,
                                    radius: 40,
                                    titleStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                                  ),
                                  PieChartSectionData(
                                    value: stats.assigned.toDouble(),
                                    title: '${stats.assigned}',
                                    color: AppColors.assigned,
                                    radius: 40,
                                    titleStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                                  ),
                                  PieChartSectionData(
                                    value: stats.inProgress.toDouble(),
                                    title: '${stats.inProgress}',
                                    color: AppColors.inProgress,
                                    radius: 40,
                                    titleStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                                  ),
                                  PieChartSectionData(
                                    value: stats.closed.toDouble(),
                                    title: '${stats.closed}',
                                    color: AppColors.closed,
                                    radius: 40,
                                    titleStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 2,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _ChartLegend(color: AppColors.open, label: 'Baru', value: stats.open),
                                const SizedBox(height: 10),
                                _ChartLegend(color: AppColors.assigned, label: 'Ditugaskan', value: stats.assigned),
                                const SizedBox(height: 10),
                                _ChartLegend(color: AppColors.inProgress, label: 'Diproses', value: stats.inProgress),
                                const SizedBox(height: 10),
                                _ChartLegend(color: AppColors.closed, label: 'Ditutup', value: stats.closed),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms),
            ),

            // ── Recent Tickets ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tiket Terbaru', style: theme.textTheme.headlineSmall),
                    TextButton(
                      onPressed: () {
                        // Navigate to the tickets tab (index 1)
                        final shell = StatefulNavigationShell.of(context);
                        shell.goBranch(1);
                      },
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final ticket = recentTickets[index];
                  return _RecentTicketCard(ticket: ticket)
                      .animate()
                      .fadeIn(delay: Duration(milliseconds: 500 + index * 100))
                      .slideX(begin: 0.05);
                },
                childCount: recentTickets.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    ),
  );
}
}

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final Color color;
  final LinearGradient gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.85), size: 22),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;
  final int value;

  const _ChartLegend({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Text(
          '$value',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _RecentTicketCard extends StatelessWidget {
  final TicketEntity ticket;

  const _RecentTicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => context.push('/ticket/${ticket.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                // Priority indicator
                Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.getPriorityColor(ticket.priority),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.title,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '#${ticket.id} • ${ticket.categoryLabel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: ticket.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
