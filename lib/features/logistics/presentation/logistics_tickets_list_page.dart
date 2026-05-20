import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_ticket_detail_page.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_tickets_list_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/pending_sync_banner.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_status_chip.dart';

class LogisticsTicketsListPage extends ConsumerStatefulWidget {
  const LogisticsTicketsListPage({super.key});

  @override
  ConsumerState<LogisticsTicketsListPage> createState() =>
      _LogisticsTicketsListPageState();
}

class _LogisticsTicketsListPageState extends ConsumerState<LogisticsTicketsListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final user = ref.read(logisticsSessionUserProvider).valueOrNull;
      if (user == null) return;
      final args = LogisticsTicketsListArgs(
        userId: user.id ?? '',
        role: user.rol ?? '',
      );
      ref.read(logisticsTicketsListNotifierProvider(args).notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(logisticsSessionUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tickets asignados')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (user) {
          final provider = logisticsTicketsListNotifierProvider(
            LogisticsTicketsListArgs(
              userId: user.id ?? '',
              role: user.rol ?? '',
            ),
          );
          final vm = ref.watch(provider);
          final notifier = ref.read(provider.notifier);

          return RefreshIndicator(
            onRefresh: notifier.refresh,
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                const PendingSyncBanner(pendingCount: 0),
                if (vm.errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(vm.errorMessage),
                  ),
                if (vm.tickets.isEmpty && !vm.isLoading)
                  Center(child: NoDataWidget(text: 'No tienes tickets asignados')),
                for (final ticket in vm.tickets)
                  _TicketCard(
                    ticket: ticket,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => LogisticsTicketDetailPage(seed: ticket),
                      ),
                    ),
                  ),
                if (vm.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.onTap,
  });

  final LogisticsTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(ticket.code ?? 'Ticket ${ticket.id ?? ''}'),
        subtitle: Text(
          [
            if (ticket.customerName != null) ticket.customerName,
            if (ticket.address != null) ticket.address,
          ].join(' - '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: TicketStatusChip(status: ticket.status ?? ''),
      ),
    );
  }
}
