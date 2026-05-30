import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_tickets_list_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/pending_sync_banner.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_status_chip.dart';

class LogisticsTicketsListPage extends ConsumerStatefulWidget {
  const LogisticsTicketsListPage({super.key});

  @override
  ConsumerState<LogisticsTicketsListPage> createState() =>
      _LogisticsTicketsListPageState();
}

class _LogisticsTicketsListPageState
    extends ConsumerState<LogisticsTicketsListPage>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  var _selectedTab = _TicketsTab.todos;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
        status: _selectedTab.statusQuery,
      );
      ref.read(logisticsTicketsListNotifierProvider(args).notifier).loadMore();
    }
  }

  Future<void> _refreshVisibleTab() async {
    final user = ref.read(logisticsSessionUserProvider).valueOrNull;
    if (user == null) return;
    final args = LogisticsTicketsListArgs(
      userId: user.id ?? '',
      role: user.rol ?? '',
      status: _selectedTab.statusQuery,
    );
    await ref.read(logisticsTicketsListNotifierProvider(args).notifier).refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshVisibleTab();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
              status: _selectedTab.statusQuery,
            ),
          );
          final vm = ref.watch(provider);
          final notifier = ref.read(provider.notifier);
          final tickets = _selectedTab.filter(vm.tickets);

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
                _TicketsTabBar(
                  selected: _selectedTab,
                  onChanged: (tab) => setState(() => _selectedTab = tab),
                ),
                const SizedBox(height: 12),
                if (tickets.isEmpty && !vm.isLoading)
                  Center(child: NoDataWidget(text: 'No tienes tickets asignados')),
                for (final ticket in tickets)
                  _TicketCard(
                    ticket: ticket,
                    onTap: () => Navigator.pushNamed(
                      context,
                      'logistics/ticket/detail',
                      arguments: ticket,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        onTap: onTap,
        title: Row(
          children: [
            Expanded(
              child: Text(
                ticket.code ?? 'Ticket ${ticket.id ?? ''}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            TicketStatusChip(status: ticket.displayStatus),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ticket.customerName ?? 'Cliente sin nombre',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  if (ticket.address != null) ticket.address,
                  if (ticket.zone != null) ticket.zone,
                ].join(' - '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                '${ticket.priority ?? 'Sin prioridad'} | ${ticket.products.length} productos',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _TicketsTab {
  todos('Todos'),
  asignados('Asignados'),
  enRuta('En ruta'),
  entregados('Entregados'),
  novedades('Novedades');

  const _TicketsTab(this.label);
  final String label;

  String? get statusQuery {
    switch (this) {
      case _TicketsTab.enRuta:
        return 'in_route';
      case _TicketsTab.entregados:
        return 'delivered';
      case _TicketsTab.novedades:
        return 'delivery_failed';
      case _TicketsTab.todos:
      case _TicketsTab.asignados:
        return null;
    }
  }

  List<LogisticsTicket> filter(List<LogisticsTicket> tickets) {
    switch (this) {
      case _TicketsTab.todos:
        return tickets;
      case _TicketsTab.asignados:
        return tickets.where((ticket) {
          final status = (ticket.status ?? '').toLowerCase();
          return status != 'in_route' &&
              status != 'delivered' &&
              status != 'delivery_failed';
        }).toList();
      case _TicketsTab.enRuta:
        return tickets
            .where((ticket) => (ticket.status ?? '').toLowerCase() == 'in_route')
            .toList();
      case _TicketsTab.entregados:
        return tickets
            .where((ticket) => (ticket.status ?? '').toLowerCase() == 'delivered')
            .toList();
      case _TicketsTab.novedades:
        return tickets
            .where((ticket) =>
                (ticket.status ?? '').toLowerCase() == 'delivery_failed')
            .toList();
    }
  }
}

class _TicketsTabBar extends StatelessWidget {
  const _TicketsTabBar({
    required this.selected,
    required this.onChanged,
  });

  final _TicketsTab selected;
  final ValueChanged<_TicketsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final tab in _TicketsTab.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: selected == tab,
                label: Text(tab.label),
                onSelected: (_) => onChanged(tab),
              ),
            ),
        ],
      ),
    );
  }
}
