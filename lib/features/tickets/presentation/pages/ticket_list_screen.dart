import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/ticket_entity.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  List<TicketEntity> _allTickets = [];

  final _tabs = const ['Semua', 'Baru', 'Diproses', 'Selesai', 'Ditutup'];
  final _statusFilters = const ['all', 'open', 'in_progress', 'resolved', 'closed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    final tickets = await SupabaseService.getTickets();
    if (mounted) {
      setState(() {
        _allTickets = tickets;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TicketEntity> _getFilteredTickets(String statusFilter) {
    var tickets = _allTickets;

    // Filter by user role
    final user = context.read<AuthBloc>().currentUser;
    if (user != null && user.isUser) {
      tickets = tickets.where((t) => t.reporterId == user.id).toList();
    }

    // Filter by status
    if (statusFilter != 'all') {
      tickets = tickets.where((t) => t.status == statusFilter).toList();
    }

    // Filter by search
    if (_searchQuery.isNotEmpty) {
      tickets = tickets
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.id.toString().contains(_searchQuery))
          .toList();
    }

    return tickets;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tiket'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorSize: TabBarIndicatorSize.label,
          labelPadding: const EdgeInsets.symmetric(horizontal: 16),
          onTap: (_) => setState(() {}),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Cari tiket...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ).animate().fadeIn(duration: 300.ms),

          // Ticket List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _statusFilters.map((filter) {
                final tickets = _getFilteredTickets(filter);
                if (tickets.isEmpty) {
                  return EmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'Tidak ada tiket',
                    subtitle: 'Belum ada tiket untuk ditampilkan',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    _loadTickets();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () async {
                          await context.push('/ticket/${tickets[index].id}');
                          _loadTickets(); // refresh setelah kembali dari detail
                        },
                        child: _TicketCard(ticket: tickets[index])
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 50 * index))
                            .slideY(begin: 0.05),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: (user?.isUser ?? true)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await context.push('/create-ticket');
                if (result == true) {
                  _loadTickets(); // refresh setelah tiket baru dibuat
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat Tiket'),
            ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.8, 0.8))
          : null,
    );
  }
}

class _TicketCard extends StatelessWidget {
  final TicketEntity ticket;

  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.getPriorityColor(ticket.priority).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _getCategoryIcon(ticket.category),
                        size: 20,
                        color: AppColors.getPriorityColor(ticket.priority),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '#${ticket.id} • ${ticket.categoryLabel}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Description preview
                Text(
                  ticket.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                // Footer - badges and info
                Row(
                  children: [
                    StatusBadge(status: ticket.status),
                    const SizedBox(width: 8),
                    PriorityBadge(priority: ticket.priority),
                    const Spacer(),
                    if (ticket.assigneeName != null)
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            ticket.assigneeName!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'network':
        return Icons.wifi_outlined;
      case 'hardware':
        return Icons.computer_outlined;
      case 'software':
        return Icons.apps_rounded;
      case 'account':
        return Icons.key_outlined;
      case 'general':
        return Icons.help_outline_rounded;
      default:
        return Icons.confirmation_number_outlined;
    }
  }
}
