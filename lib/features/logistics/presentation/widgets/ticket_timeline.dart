import 'package:flutter/material.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_event.dart';

class TicketTimeline extends StatelessWidget {
  const TicketTimeline({
    super.key,
    required this.events,
  });

  final List<LogisticsEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Text('Aun no hay eventos registrados.');
    }
    return Column(
      children: [
        for (final event in events)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.radio_button_checked, size: 18),
            title: Text(event.description ?? event.status ?? 'Evento'),
            subtitle: Text(
              [
                if (event.userName != null && event.userName!.isNotEmpty)
                  event.userName,
                if (event.createdAt != null) event.createdAt!.toLocal().toString(),
              ].join(' - '),
            ),
          ),
      ],
    );
  }
}
