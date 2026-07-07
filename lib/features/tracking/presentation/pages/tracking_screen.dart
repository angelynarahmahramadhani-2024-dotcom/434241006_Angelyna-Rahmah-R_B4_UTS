import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/ticket_log.dart';
import '../../../tickets/domain/entities/ticket_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

import '../../../tickets/domain/usecases/get_tickets_stream_usecase.dart';
import '../../../tickets/domain/usecases/get_logs_stream_usecase.dart';
import '../../../tickets/data/repositories/supabase_ticket_repository.dart';

class TrackingScreen extends StatefulWidget {
  final GetTicketsStreamUseCase getTicketsStreamUseCase;

  TrackingScreen({
    super.key,
    GetTicketsStreamUseCase? getTicketsStreamUseCase,
  }) : getTicketsStreamUseCase = getTicketsStreamUseCase ??
            GetTicketsStreamUseCase(SupabaseTicketRepository());

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.read<AuthBloc>().currentUser;
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFFAFAFA);
    final titleColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Tracking Tiket',
          style: TextStyle(
            color: titleColor,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xFFEFF1F4),
              ),
            ),
            child: IconButton(
              onPressed: () {
                setState(() {});
              },
              icon: const Icon(Icons.refresh_rounded, color: AppColors.primary, size: 20),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            margin: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xFFEFF1F4),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              indicatorSize: TabBarIndicatorSize.tab,
              labelPadding: EdgeInsets.zero,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? Colors.white.withValues(alpha: 0.7) : const Color(0xFF64748B),
              labelStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
              unselectedLabelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white.withValues(alpha: 0.7) : const Color(0xFF64748B)),
              padding: const EdgeInsets.all(4),
              tabs: const [
                Tab(text: 'Tiket Aktif'),
                Tab(text: 'Riwayat Tiket'),
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<TicketEntity>>(
        stream: widget.getTicketsStreamUseCase.call(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LoadingIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 48, color: AppColors.critical),
                  const SizedBox(height: 16),
                  Text('Gagal memuat data pelacakan',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  ElevatedButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Coba Lagi')),
                ],
              ),
            );
          }

          final allTickets = snapshot.data ?? [];
          
          // Filter tickets by User Role
          final roleFilteredTickets = allTickets.where((t) {
            if (user != null) {
              if (user.isUser && t.reporterId != user.id) return false;
              if (user.isHelpdesk && t.assigneeId != user.id) return false;
            }
            return true;
          }).toList();

          final activeTickets = roleFilteredTickets
              .where((t) => t.status == 'open' || t.status == 'assigned' || t.status == 'in_progress')
              .toList();

          final historyTickets = roleFilteredTickets
              .where((t) => t.status == 'closed')
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              // --- TAB 1: ACTIVE TICKETS ---
              activeTickets.isEmpty
                  ? const EmptyState(
                      icon: Icons.track_changes_rounded,
                      title: 'Tidak ada tiket aktif',
                      subtitle: 'Semua tiket Anda telah diselesaikan',
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        setState(() {});
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(24),
                        itemCount: activeTickets.length,
                        itemBuilder: (context, index) {
                          final ticket = activeTickets[index];
                          return _TrackingCard(ticket: ticket)
                              .animate()
                              .fadeIn(delay: Duration(milliseconds: 100 * index))
                              .slideY(begin: 0.03);
                        },
                      ),
                    ),

              // --- TAB 2: HISTORY TICKETS ---
              historyTickets.isEmpty
                  ? const EmptyState(
                      icon: Icons.history_rounded,
                      title: 'Tidak ada riwayat',
                      subtitle: 'Belum ada tiket yang selesai ditangani',
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        setState(() {});
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(24),
                        itemCount: historyTickets.length,
                        itemBuilder: (context, index) {
                          final ticket = historyTickets[index];
                          return _TrackingCard(ticket: ticket)
                              .animate()
                              .fadeIn(delay: Duration(milliseconds: 100 * index))
                              .slideY(begin: 0.03);
                        },
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}

class _TrackingCard extends StatelessWidget {
  final TicketEntity ticket;

  const _TrackingCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFEFF1F4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.02) : const Color(0xFFFAFAFA),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.white10 : const Color(0xFFEFF1F4),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.confirmation_number_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${ticket.id} - ${ticket.title}',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        ticket.categoryLabel,
                        style: TextStyle(
                          color: isDark ? Colors.grey[400] : const Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: ticket.status),
              ],
            ),
          ),

          // Stepper pelacakan 3 langkah (Open -> In Progress -> Close)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: _TrackingStepper(
              currentStatus: ticket.status,
            ),
          ),

          // Realtime Last Activity Footer
          StreamBuilder<List<TicketLog>>(
            stream: GetLogsStreamUseCase(SupabaseTicketRepository()).call(ticket.id),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SizedBox.shrink();
              }
              final logs = snapshot.data!;
              final lastLog = logs.last;

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.02) : const Color(0xFFFBFBFB),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: isDark ? Colors.white10 : const Color(0xFFEFF1F4),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${lastLog.actorName} ${lastLog.actionLabel}',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.relative(lastLog.createdAt),
                            style: TextStyle(
                              color: isDark ? Colors.grey[500] : const Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TrackingStepper extends StatelessWidget {
  final String currentStatus;

  const _TrackingStepper({required this.currentStatus});

  int get _currentStep {
    switch (currentStatus) {
      case 'open':
        return 0;
      case 'assigned':
      case 'in_progress':
        return 1;
      case 'closed':
        return 2;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = [
      {'label': 'Open', 'icon': Icons.add_circle_outline, 'color': AppColors.open},
      {'label': 'In Progress', 'icon': Icons.autorenew_rounded, 'color': AppColors.inProgress},
      {'label': 'Close', 'icon': Icons.check_circle_outline_rounded, 'color': AppColors.resolved},
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex < _currentStep;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 19.5),
              child: Container(
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  gradient: isCompleted
                      ? LinearGradient(
                          colors: [
                            steps[stepIndex]['color'] as Color,
                            steps[stepIndex + 1]['color'] as Color,
                          ],
                        )
                      : null,
                  color: isCompleted
                      ? null
                      : (isDark ? const Color(0xFF334155) : Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
        }

        // Step dot
        final stepIndex = index ~/ 2;
        final isCompleted = stepIndex < _currentStep;
        final isCurrent = stepIndex == _currentStep;
        final step = steps[stepIndex];
        final stepColor = step['color'] as Color;

        return Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isCompleted || isCurrent
                    ? stepColor
                    : (isDark ? const Color(0xFF1E293B) : Colors.grey.shade200),
                shape: BoxShape.circle,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: stepColor.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
                border: isCurrent
                    ? Border.all(
                        color: stepColor.withValues(alpha: 0.5), width: 2.5)
                    : null,
              ),
              child: Icon(
                step['icon'] as IconData,
                size: 20,
                color: isCompleted || isCurrent
                    ? Colors.white
                    : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              step['label'] as String,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isCurrent || isCompleted
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: isCurrent
                    ? stepColor
                    : isCompleted
                        ? stepColor.withValues(alpha: 0.7)
                        : (isDark ? Colors.grey.shade600 : Colors.grey.shade500),
              ),
            ),
          ],
        );
      }),
    );
  }
}
