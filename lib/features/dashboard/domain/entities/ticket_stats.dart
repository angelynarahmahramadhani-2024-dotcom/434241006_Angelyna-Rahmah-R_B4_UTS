import 'package:equatable/equatable.dart';

class TicketStats extends Equatable {
  final int total;
  final int open;
  final int inProgress;
  final int resolved;
  final int closed;

  const TicketStats({
    required this.total,
    required this.open,
    required this.inProgress,
    required this.resolved,
    required this.closed,
  });

  @override
  List<Object?> get props => [total, open, inProgress, resolved, closed];
}
