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
  late LogisticsTicketDetailArgs _args;

  @override
  Future<LogisticsTicket?> build(LogisticsTicketDetailArgs arg) async {
    _args = arg;
    if (arg.ticketId.isEmpty) return arg.seed;
    final remote = await ref.read(logisticsRepositoryProvider).getTicketById(arg.ticketId);
    return remote ?? arg.seed;
  }

  Future<bool> changeStatus(String status) async {
    final current = state.valueOrNull ?? _args.seed;
    final ticketId = current?.id ?? _args.ticketId;
    if (ticketId.isEmpty || status.isEmpty) return false;

    ref.read(logisticsTicketStatusSubmittingProvider(ticketId).notifier).state = true;
    try {
      final updated = await ref.read(logisticsRepositoryProvider).changeStatus(
            ticketId: ticketId,
            status: status,
          );
      if (updated == null) {
        final fallback = await ref.read(logisticsRepositoryProvider).getTicketById(ticketId);
        state = AsyncData(fallback ?? current);
        return false;
      }
      state = AsyncData(updated);
      ref.read(logisticsTicketsRefreshSignalProvider.notifier).state++;
      return true;
    } finally {
      ref.read(logisticsTicketStatusSubmittingProvider(ticketId).notifier).state = false;
    }
  }

  void setTicket(LogisticsTicket ticket) {
    state = AsyncData(ticket);
    ref.read(logisticsTicketsRefreshSignalProvider.notifier).state++;
  }
}

final logisticsTicketDetailProvider = AsyncNotifierProvider.autoDispose
    .family<LogisticsTicketDetailNotifier, LogisticsTicket?, LogisticsTicketDetailArgs>(
  LogisticsTicketDetailNotifier.new,
);

final logisticsTicketStatusSubmittingProvider =
    StateProvider.autoDispose.family<bool, String>((ref, ticketId) => false);
