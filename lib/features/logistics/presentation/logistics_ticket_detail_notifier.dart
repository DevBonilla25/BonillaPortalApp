import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class LogisticsTicketDetailArgs {
  const LogisticsTicketDetailArgs({
    required this.ticketId,
    this.seed,
  });

  final String ticketId;
  final LogisticsTicket? seed;

  @override
  bool operator ==(Object other) {
    return other is LogisticsTicketDetailArgs && other.ticketId == ticketId;
  }

  @override
  int get hashCode => ticketId.hashCode;
}

class LogisticsTicketDetailNotifier
    extends AutoDisposeFamilyAsyncNotifier<LogisticsTicket?, LogisticsTicketDetailArgs> {
  @override
  Future<LogisticsTicket?> build(LogisticsTicketDetailArgs arg) async {
    if (arg.ticketId.isEmpty) return arg.seed;
    final remote = await ref.read(logisticsRepositoryProvider).getTicketById(arg.ticketId);
    return remote ?? arg.seed;
  }
}

final logisticsTicketDetailProvider = AsyncNotifierProvider.autoDispose
    .family<LogisticsTicketDetailNotifier, LogisticsTicket?, LogisticsTicketDetailArgs>(
  LogisticsTicketDetailNotifier.new,
);
