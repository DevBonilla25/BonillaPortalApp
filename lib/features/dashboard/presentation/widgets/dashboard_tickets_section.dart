import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_mock_data.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_ticket_card.dart';

class DashboardTicketsSection extends StatefulWidget {
  const DashboardTicketsSection({super.key});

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
                _TicketListTab(tickets: DashboardMockData.forTab(tab)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketListTab extends StatelessWidget {
  const _TicketListTab({required this.tickets});

  final List<DashboardTicketItem> tickets;

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return Center(
        child: Text(
          'No hay tickets en este estado',
          style: TextStyle(
            color: MyColors.secondyColorOpacity,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ListView.builder(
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
    );
  }
}
