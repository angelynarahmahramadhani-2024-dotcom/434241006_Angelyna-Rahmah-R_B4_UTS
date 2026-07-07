import 'package:equatable/equatable.dart';

class TicketStats extends Equatable {
  final int total;
  final int open;
  final int assigned;
  final int inProgress;
  final int closed;

  const TicketStats({
    required this.total,
    required this.open,
    required this.assigned,
    required this.inProgress,
    required this.closed,
  });

  @override
  List<Object?> get props => [total, open, assigned, inProgress, closed];
}
