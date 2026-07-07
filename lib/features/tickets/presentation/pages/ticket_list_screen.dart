import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/ticket_entity.dart';
import '../../domain/usecases/get_tickets_usecase.dart';
import '../../domain/usecases/get_helpdesk_users_usecase.dart';
import '../../data/repositories/supabase_ticket_repository.dart';

class TicketListScreen extends StatefulWidget {
  final GetTicketsUseCase getTicketsUseCase;
  final GetHelpdeskUsersUseCase getHelpdeskUsersUseCase;

  TicketListScreen({
    super.key,
    GetTicketsUseCase? getTicketsUseCase,
    GetHelpdeskUsersUseCase? getHelpdeskUsersUseCase,
  })  : getTicketsUseCase = getTicketsUseCase ?? GetTicketsUseCase(SupabaseTicketRepository()),
        getHelpdeskUsersUseCase = getHelpdeskUsersUseCase ?? GetHelpdeskUsersUseCase(SupabaseTicketRepository());

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();
  String _searchQuery = '';
  List<TicketEntity> _allTickets = [];
  bool _isLoading = true;

  // Pagination (#10)
  static const _pageSize = 20;
  int _currentPage = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // Admin filter by helpdesk (#6)
  List<UserEntity> _helpdeskUsers = [];
  String? _selectedHelpdeskId;

  late final List<String> _tabs;
  late final List<String> _statusFilters;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().currentUser;
    if (user?.isHelpdesk == true) {
      _tabs = const ['Semua', 'Baru', 'Ditugaskan', 'Diproses', 'Ditutup'];
      _statusFilters = const ['all', 'open', 'assigned', 'in_progress', 'closed'];
    } else {
      _tabs = const ['Semua', 'Baru', 'Diproses', 'Ditutup'];
      _statusFilters = const ['all', 'open', 'in_progress', 'closed'];
    }
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadTickets();
    _loadHelpdeskUsers();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadTickets() async {
    setState(() => _isLoading = true);
    // Beri jeda kecil agar header JWT Supabase sinkron setelah proses login
    await Future.delayed(const Duration(milliseconds: 300));
    final tickets = await widget.getTicketsUseCase.call(limit: _pageSize, offset: 0);
    if (mounted) {
      setState(() {
        _allTickets = tickets;
        _currentPage = 0;
        _hasMore = tickets.length == _pageSize;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreTickets() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    final newTickets = await widget.getTicketsUseCase.call(
      limit: _pageSize,
      offset: (_currentPage + 1) * _pageSize,
    );
    if (mounted) {
      setState(() {
        _currentPage++;
        _allTickets.addAll(newTickets);
        _hasMore = newTickets.length == _pageSize;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadHelpdeskUsers() async {
    final users = await widget.getHelpdeskUsersUseCase.call();
    if (mounted) setState(() => _helpdeskUsers = users);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMoreTickets();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<TicketEntity> _getFilteredTickets(String statusFilter) {
    var tickets = _allTickets;

    // Filter by user role (#6)
    final user = context.read<AuthBloc>().currentUser;
    if (user != null) {
      if (user.isUser) {
        // User: hanya tiket miliknya
        tickets = tickets.where((t) => t.reporterId == user.id).toList();
      } else if (user.isHelpdesk) {
        // Helpdesk: hanya tiket yang ditugaskan padanya
        tickets = tickets.where((t) => t.assigneeId == user.id).toList();
      } else if (user.isAdmin && _selectedHelpdeskId != null) {
        // Admin: filter berdasarkan helpdesk yang dipilih
        tickets = tickets.where((t) => t.assigneeId == _selectedHelpdeskId).toList();
      }
      // Admin tanpa filter: lihat semua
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
    final theme = Theme.of(context);
    final user = context.read<AuthBloc>().currentUser;

    if (_isLoading) {
      return const Scaffold(body: Center(child: LoadingIndicator()));
    }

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

          // Admin: Dropdown filter by helpdesk (#6)
          if (user?.isAdmin == true && _helpdeskUsers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.filter_list_rounded,
                      size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('Filter Helpdesk:',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: theme.colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _selectedHelpdeskId,
                          isExpanded: true,
                          hint: const Text('Semua', style: TextStyle(fontSize: 13)),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Semua Helpdesk'),
                            ),
                            ..._helpdeskUsers.map((u) => DropdownMenuItem(
                                  value: u.id,
                                  child: Text(u.fullName),
                                )),
                          ],
                          onChanged: (val) => setState(() => _selectedHelpdeskId = val),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),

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
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: tickets.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == tickets.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      }
                      return GestureDetector(
                        onTap: () async {
                          await context.push('/ticket/${tickets[index].id}');
                          _loadTickets(); // refresh setelah kembali dari detail
                        },
                        child: _TicketCard(ticket: tickets[index])
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 50 * (index % _pageSize)))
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
      // #5: FAB muncul untuk SEMUA role
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await context.push('/create-ticket');
          if (result == true) {
            _loadTickets();
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat Tiket'),
      ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.8, 0.8)),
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
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.08),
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
