import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_ticket_detail_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_products_list.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_status_chip.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_timeline.dart';

class LogisticsTicketDetailPage extends ConsumerWidget {
  const LogisticsTicketDetailPage({
    super.key,
    this.seed,
  });

  final LogisticsTicket? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeSeed = _seedFromRoute(context) ?? seed;
    final ticketId = routeSeed?.id ?? '';
    final provider = logisticsTicketDetailProvider(
      LogisticsTicketDetailArgs(ticketId: ticketId, seed: routeSeed),
    );
    final ticketAsync = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(title: Text(routeSeed?.code ?? 'Detalle de ticket')),
      body: ticketAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (ticket) {
          if (ticket == null) {
            return const Center(child: Text('No se pudo cargar el ticket.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      ticket.customerName ?? 'Cliente sin nombre',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  TicketStatusChip(status: ticket.status ?? ''),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(label: 'Prioridad', value: ticket.priority),
              _InfoRow(label: 'Telefono', value: ticket.customerPhone),
              _InfoRow(label: 'Direccion', value: ticket.address),
              _InfoRow(label: 'Referencia', value: ticket.reference),
              _InfoRow(label: 'Zona', value: ticket.zone),
              _InfoRow(label: 'Observaciones', value: ticket.observations),
              const SizedBox(height: 18),
              _SectionTitle(title: 'Productos'),
              TicketProductsList(products: ticket.products),
              const SizedBox(height: 18),
              _SectionTitle(title: 'Timeline'),
              TicketTimeline(events: ticket.events),
              const SizedBox(height: 18),
              _SectionTitle(title: 'Acciones'),
              const Text(
                'Las acciones de cambio de estado se habilitaran en la Fase 3.',
              ),
            ],
          );
        },
      ),
    );
  }

  LogisticsTicket? _seedFromRoute(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is LogisticsTicket) return args;
    if (args is Map) {
      return LogisticsTicket.fromJson(Map<String, dynamic>.from(args));
    }
    return null;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(child: Text(value!)),
        ],
      ),
    );
  }
}
