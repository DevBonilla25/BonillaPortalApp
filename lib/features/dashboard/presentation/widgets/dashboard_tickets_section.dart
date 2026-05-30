import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_ticket_card.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class DashboardTicketsSection extends StatefulWidget {
  const DashboardTicketsSection({
    super.key,
    required this.tickets,
    required this.onRefresh,
  });

  final List<LogisticsTicket> tickets;
  final Future<void> Function() onRefresh;

  @override
  State<DashboardTicketsSection> createState() => _DashboardTicketsSectionState();
}

class _DashboardTicketsSectionState extends State<DashboardTicketsSection>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: DashboardTicketTab.values.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: MyColors.secondyColor,
          unselectedLabelColor: MyColors.secondyColorOpacity,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          indicatorColor: MyColors.secondyColor,
          indicatorWeight: 3,
          dividerColor: MyColors.outline,
          tabs: [
            for (final tab in DashboardTicketTab.values)
              Tab(text: tab.label),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              for (final tab in DashboardTicketTab.values)
                _TicketListTab(
                  tickets: _itemsForTab(widget.tickets, tab),
                  onRefresh: widget.onRefresh,
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<DashboardTicketItem> _itemsForTab(
    List<LogisticsTicket> tickets,
    DashboardTicketTab tab,
  ) {
    final items = tickets.map(DashboardTicketItem.fromLogisticsTicket).toList();
    switch (tab) {
      case DashboardTicketTab.asignados:
        return items.where((t) => t.tabKey == 'asignados').toList();
      case DashboardTicketTab.enRuta:
        return items.where((t) => t.tabKey == 'en_ruta').toList();
      case DashboardTicketTab.entregados:
        return items.where((t) => t.tabKey == 'entregados').toList();
      case DashboardTicketTab.todos:
        return items;
    }
  }
}

class _TicketListTab extends StatelessWidget {
  const _TicketListTab({
    required this.tickets,
    required this.onRefresh,
  });

  final List<DashboardTicketItem> tickets;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
          children: [
            Center(
              child: Text(
                'No hay tickets en este estado',
                style: TextStyle(
                  color: MyColors.secondyColorOpacity,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: tickets.length,
        itemBuilder: (context, index) {
          final ticket = tickets[index];
          return DashboardTicketCard(
            ticket: ticket,
            onTap: () {
              Navigator.pushNamed(
                context,
                'logistics/ticket/detail',
                arguments: {'id': ticket.id},
              );
            },
          );
        },
      ),
    );
  }
}

enum DashboardTicketTab {
  asignados('Asignados'),
  enRuta('En ruta'),
  entregados('Entregados'),
  todos('Todos');

  const DashboardTicketTab(this.label);
  final String label;
}
