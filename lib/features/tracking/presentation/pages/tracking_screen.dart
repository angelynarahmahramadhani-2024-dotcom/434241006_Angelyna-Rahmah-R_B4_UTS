import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/ticket_log.dart';
import '../../../tickets/domain/entities/ticket_entity.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  List<TicketEntity> _activeTickets = [];
  Map<int, List<TicketLog>> _logsMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final tickets = await SupabaseService.getTickets();
    final activeTickets = tickets
        .where((t) => t.status == 'open' || t.status == 'in_progress')
        .toList();

    final Map<int, List<TicketLog>> logsMap = {};
    for (final ticket in activeTickets) {
      logsMap[ticket.id] = await SupabaseService.getLogsForTicket(ticket.id);
    }

    if (mounted) {
      setState(() {
        _activeTickets = activeTickets;
        _logsMap = logsMap;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tracking Tiket')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking Tiket'),
      ),
      body: _activeTickets.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.track_changes_rounded, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('Tidak ada tiket aktif', style: theme.textTheme.headlineSmall),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _activeTickets.length,
              itemBuilder: (context, index) {
                final ticket = _activeTickets[index];
                final logs = _logsMap[ticket.id] ?? [];
                return _TrackingCard(ticket: ticket, logs: logs)
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 100 * index))
                    .slideY(begin: 0.03);
              },
            ),
    );
  }
}

class _TrackingCard extends StatelessWidget {
  final TicketEntity ticket;
  final List<TicketLog> logs;

  const _TrackingCard({required this.ticket, required this.logs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.getStatusColor(ticket.status).withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${ticket.id} - ${ticket.title}',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ticket.categoryLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: ticket.status),
              ],
            ),
          ),

          // Tracking Steps
          Padding(
            padding: const EdgeInsets.all(16),
            child: _TrackingStepper(
              currentStatus: ticket.status,
            ),
          ),

          // Recent Activity
          if (logs.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aktivitas Terakhir',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${logs.last.actorName} ${logs.last.actionLabel}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    DateFormatter.format(logs.last.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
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
      case 'in_progress':
        return 1;
      case 'resolved':
        return 2;
      case 'closed':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      {'label': 'Dibuat', 'icon': Icons.add_circle_outline},
      {'label': 'Diproses', 'icon': Icons.autorenew_rounded},
      {'label': 'Selesai', 'icon': Icons.check_circle_outline},
      {'label': 'Ditutup', 'icon': Icons.archive_outlined},
    ];

    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex < _currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: isCompleted ? AppColors.resolved : Colors.grey.shade300,
            ),
          );
        }
        // Step dot
        final stepIndex = index ~/ 2;
        final isCompleted = stepIndex < _currentStep;
        final isCurrent = stepIndex == _currentStep;
        final step = steps[stepIndex];

        return Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.resolved
                    : isCurrent
                        ? AppColors.primary
                        : Colors.grey.shade200,
                shape: BoxShape.circle,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                step['icon'] as IconData,
                size: 18,
                color: isCompleted || isCurrent ? Colors.white : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              step['label'] as String,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                color: isCurrent ? AppColors.primary : Colors.grey.shade500,
              ),
            ),
          ],
        );
      }),
    );
  }
}
