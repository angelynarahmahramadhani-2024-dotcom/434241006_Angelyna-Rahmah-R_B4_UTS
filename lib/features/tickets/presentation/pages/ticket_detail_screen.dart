import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/ticket_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../../tracking/domain/entities/ticket_log.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _detailTabCtrl;
  final _commentCtrl = TextEditingController();
  TicketEntity? ticket;
  List<CommentEntity> comments = [];
  List<TicketLog> logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _detailTabCtrl = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final t = await SupabaseService.getTicketById(widget.ticketId);
    final c = await SupabaseService.getCommentsForTicket(widget.ticketId);
    final l = await SupabaseService.getLogsForTicket(widget.ticketId);
    if (mounted) {
      setState(() {
        ticket = t;
        comments = c;
        logs = l;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _detailTabCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.read<AuthBloc>().currentUser;
    final isStaff = user?.isStaff ?? false;

    if (_isLoading || ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Memuat...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final t = ticket!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Tiket #${t.id}'),
        actions: [
          if (isStaff)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) => _handleAction(value),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'assign', child: Text('Tugaskan')),
                const PopupMenuItem(value: 'in_progress', child: Text('Tandai Diproses')),
                const PopupMenuItem(value: 'resolved', child: Text('Tandai Selesai')),
                const PopupMenuItem(value: 'closed', child: Text('Tutup Tiket')),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Ticket Info Header ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 12),
                // Badges row
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(status: t.status),
                    PriorityBadge(priority: t.priority),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.category_outlined, size: 13, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Text(
                            t.categoryLabel,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 14),
                // Meta info
                Row(
                  children: [
                    _MetaChip(icon: Icons.person_outline, label: t.reporterName ?? '-'),
                    const SizedBox(width: 12),
                    _MetaChip(icon: Icons.access_time, label: DateFormatter.format(t.createdAt)),
                  ],
                ),
                if (t.assigneeName != null) ...[
                  const SizedBox(height: 6),
                  _MetaChip(
                    icon: Icons.support_agent_rounded,
                    label: 'Ditangani: ${t.assigneeName}',
                  ),
                ],
              ],
            ),
          ),

          // ── Tabs ──
          TabBar(
            controller: _detailTabCtrl,
            tabs: const [
              Tab(text: 'Detail'),
              Tab(text: 'Komentar'),
              Tab(text: 'Riwayat'),
            ],
          ),

          // ── Tab Content ──
          Expanded(
            child: TabBarView(
              controller: _detailTabCtrl,
              children: [
                // Detail Tab
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deskripsi',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.6,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                      if (t.attachmentUrls.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Lampiran',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: t.attachmentUrls.map((url) {
                            return Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.image_outlined),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ).animate().fadeIn(),

                // Comments Tab
                Column(
                  children: [
                    Expanded(
                      child: comments.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey),
                                  SizedBox(height: 12),
                                  Text('Belum ada komentar'),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: comments.length,
                              itemBuilder: (context, index) {
                                return _CommentBubble(comment: comments[index])
                                    .animate()
                                    .fadeIn(delay: Duration(milliseconds: 100 * index));
                              },
                            ),
                    ),
                    // Comment input
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        border: Border(
                          top: BorderSide(
                            color: theme.colorScheme.outline.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Fitur upload file')),
                              );
                            },
                            icon: Icon(
                              Icons.attach_file_rounded,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _commentCtrl,
                              decoration: InputDecoration(
                                hintText: 'Tulis komentar...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: () async {
                              if (_commentCtrl.text.isNotEmpty) {
                                final newComment = await SupabaseService.addComment(
                                  ticketId: widget.ticketId,
                                  authorId: user?.id ?? 'usr-003',
                                  authorName: user?.fullName ?? 'User',
                                  authorRole: user?.role ?? 'user',
                                  body: _commentCtrl.text,
                                );
                                if (newComment != null) {
                                  final updatedLogs = await SupabaseService.getLogsForTicket(widget.ticketId);
                                  setState(() {
                                    comments.add(newComment);
                                    logs = updatedLogs;
                                    _commentCtrl.clear();
                                  });
                                }
                              }
                            },
                            icon: const Icon(Icons.send_rounded, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // History/Tracking Tab
                logs.isEmpty
                    ? const Center(child: Text('Tidak ada riwayat'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: logs.length,
                        itemBuilder: (context, index) {
                          final log = logs[index];
                          final isLast = index == logs.length - 1;
                          return _TimelineItem(log: log, isLast: isLast)
                              .animate()
                              .fadeIn(delay: Duration(milliseconds: 100 * index));
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleAction(String action) async {
    final user = context.read<AuthBloc>().currentUser;
    String message;
    
    switch (action) {
      case 'assign':
        _showAssignDialog();
        return;
      case 'in_progress':
      case 'resolved':
      case 'closed':
        final updated = await SupabaseService.updateTicketStatus(
          ticketId: widget.ticketId,
          newStatus: action,
          actorId: user?.id ?? 'usr-002',
          actorName: user?.fullName ?? 'Helpdesk',
        );
        if (updated != null) {
          final updatedLogs = await SupabaseService.getLogsForTicket(widget.ticketId);
          setState(() {
            ticket = updated;
            logs = updatedLogs;
          });
          message = 'Status tiket diubah ke "${updated.statusLabel}"';
        } else {
          message = 'Gagal mengubah status';
        }
        break;
      default:
        return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.resolved),
    );
  }

  void _showAssignDialog() {
    final user = context.read<AuthBloc>().currentUser;
    SupabaseService.getHelpdeskUsers().then((helpdeskUsers) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Tugaskan Tiket'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: helpdeskUsers.map((u) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(u.initials, style: const TextStyle(fontSize: 13)),
                ),
                title: Text(u.fullName),
                subtitle: Text(u.roleLabel),
                onTap: () async {
                  Navigator.pop(ctx);
                  final updated = await SupabaseService.assignTicket(
                    ticketId: widget.ticketId,
                    assigneeId: u.id,
                    assigneeName: u.fullName,
                    actorId: user?.id ?? 'usr-001',
                    actorName: user?.fullName ?? 'Admin',
                  );
                  if (updated != null) {
                    final updatedLogs = await SupabaseService.getLogsForTicket(widget.ticketId);
                    setState(() {
                      ticket = updated;
                      logs = updatedLogs;
                    });
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Tiket ditugaskan ke ${u.fullName}'),
                        backgroundColor: AppColors.resolved,
                      ),
                    );
                  }
                },
              );
            }).toList(),
          ),
        ),
      );
    });
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _CommentBubble extends StatelessWidget {
  final CommentEntity comment;

  const _CommentBubble({required this.comment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isStaff = comment.authorRole == 'helpdesk' || comment.authorRole == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: isStaff
                ? AppColors.accent.withValues(alpha: 0.15)
                : AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              comment.authorInitials,
              style: TextStyle(
                color: isStaff ? AppColors.accent : AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.authorName,
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
                    ),
                    if (isStaff) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          comment.authorRole == 'admin' ? 'Admin' : 'Helpdesk',
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      DateFormatter.format(comment.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isStaff
                        ? AppColors.accent.withValues(alpha: 0.06)
                        : theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                      bottomRight: Radius.circular(14),
                    ),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    comment.body,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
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

class _TimelineItem extends StatelessWidget {
  final TicketLog log;
  final bool isLast;

  const _TimelineItem({required this.log, required this.isLast});

  IconData get _icon {
    switch (log.action) {
      case 'created':
        return Icons.add_circle_outline_rounded;
      case 'status_changed':
        return Icons.swap_horiz_rounded;
      case 'assigned':
        return Icons.person_add_alt_1_rounded;
      case 'commented':
        return Icons.chat_bubble_outline_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  Color get _color {
    switch (log.action) {
      case 'created':
        return AppColors.open;
      case 'status_changed':
        return AppColors.inProgress;
      case 'assigned':
        return AppColors.accent;
      case 'commented':
        return AppColors.primary;
      default:
        return AppColors.closed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line + dot
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon, size: 16, color: _color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: theme.colorScheme.outline.withValues(alpha: 0.15),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.actorName,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    log.actionLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormatter.format(log.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
