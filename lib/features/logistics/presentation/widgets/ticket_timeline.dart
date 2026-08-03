import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_evidence.dart';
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
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            'Aún no hay eventos registrados.',
            style: TextStyle(color: MyColors.secondyColorOpacity),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < events.length; i++)
            _TimelineItem(
              event: events[i],
              isFirst: i == 0,
              isLast: i == events.length - 1,
              color: _colorForStatus(events[i].newStatus ?? events[i].status),
            ),
        ],
      ),
    );
  }

  Color _colorForStatus(String? status) {
    final s = (status ?? '').toLowerCase();
    if (s == 'delivered' || s == 'loaded' || s == 'arrived_back') {
      return Colors.green;
    }
    if (s == 'delivery_failed' || s == 'cancelled') return Colors.red;
    if (s == 'in_route' || s == 'dispatched') return Colors.blue;
    if (s == 'picking' || s == 'loading') return Colors.orange;
    if (s == 'returning') return const Color(0xFF071E4A);
    if (s.contains('entregado') || s.contains('complet')) return Colors.green;
    if (s.contains('novedad') || s.contains('fall')) return Colors.red;
    if (s.contains('ruta') || s.contains('despach')) return Colors.blue;
    if (s.contains('prepar') || s.contains('carg')) return Colors.orange;
    if (s.contains('retorno')) return const Color(0xFF071E4A);
    if (s.contains('llegada')) return Colors.teal;
    return Colors.blueGrey;
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.event,
    required this.isFirst,
    required this.isLast,
    required this.color,
  });

  final LogisticsEvent event;
  final bool isFirst;
  final bool isLast;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final title = _eventTitle(event);
    final detail = _eventDetail(event);
    final statusLabel = _statusLabel(event.newStatus ?? event.status);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                if (!isFirst)
                  Container(
                    width: 2,
                    height: 8,
                    color: color.withOpacity(0.3),
                  ),
                Container(
                  width: isFirst ? 14 : 10,
                  height: isFirst ? 14 : 10,
                  decoration: BoxDecoration(
                    color: isFirst ? color : Colors.transparent,
                    border: Border.all(color: color, width: 2.5),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: color.withOpacity(0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: MyColors.secondyColor,
                            fontWeight: isFirst ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (statusLabel.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (detail.isNotEmpty) ...[
                    Text(
                      detail,
                      style: TextStyle(
                        color: MyColors.secondyColorOpacity,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Row(
                    children: [
                      if (event.userName != null &&
                          event.userName!.isNotEmpty) ...[
                        Icon(Icons.person_outline,
                            size: 12, color: MyColors.secondyColorOpacity),
                        const SizedBox(width: 3),
                        Text(
                          event.userName!,
                          style: TextStyle(
                            color: MyColors.secondyColorOpacity,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      if (event.createdAt != null) ...[
                        Icon(Icons.access_time,
                            size: 12, color: MyColors.secondyColorOpacity),
                        const SizedBox(width: 3),
                        Text(
                          _formatDate(event.createdAt!),
                          style: TextStyle(
                            color: MyColors.secondyColorOpacity,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (event.observation != null &&
                      event.observation!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        event.observation!,
                        style: TextStyle(
                          color: MyColors.secondyColorOpacity,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                  if (event.evidences.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _EvidenceStrip(evidences: event.evidences),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'es').format(date.toLocal());
    } catch (_) {
      return DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());
    }
  }

  String _eventTitle(LogisticsEvent event) {
    if (_isNovelty(event.type) ||
        _isNovelty(event.status) ||
        _isNovelty(event.newStatus)) {
      return 'Novedad';
    }

    final previous = _statusLabel(event.previousStatus);
    final next = _statusLabel(event.newStatus ?? event.status);
    if (previous.isNotEmpty && next.isNotEmpty && previous != next) {
      return '$previous -> $next';
    }
    if (next.isNotEmpty) return next;

    final type = _eventTypeLabel(event.type);
    if (type.isNotEmpty) return type;

    return 'Evento registrado';
  }

  String _eventDetail(LogisticsEvent event) {
    final pieces = <String>[];
    final type = _eventTypeLabel(event.type);
    if (type.isNotEmpty) pieces.add(type);

    final description = event.description?.trim();
    if (description != null &&
        description.isNotEmpty &&
        description.toLowerCase() != 'cambio desde app') {
      pieces.add(description);
    }

    final observation = event.observation?.trim();
    if (observation != null && observation.isNotEmpty) {
      pieces.add(observation);
    }

    return pieces.join(' - ');
  }

  String _eventTypeLabel(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'status_changed':
        return 'Cambio de estado';
      case 'evidence':
      case 'evidence_uploaded':
      case 'delivery_evidence':
        return 'Evidencia de entrega';
      case 'resources_assigned':
        return 'Recursos asignados';
      case 'sent_to_warehouse':
        return 'Enviado a bodega';
      case 'created':
        return 'Creacion de ticket';
      default:
        return '';
    }
  }

  bool _isNovelty(String? value) {
    final text = (value ?? '').toLowerCase();
    return text.contains('novelty') ||
        text.contains('novedad') ||
        text == 'delivery_failed';
  }

  String _statusLabel(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'created':
        return 'Creado';
      case 'sent_to_warehouse':
        return 'Enviado a bodega';
      case 'assigned_to_warehouse':
        return 'Asignado a bodega';
      case 'picking':
        return 'Preparacion';
      case 'loading':
        return 'Carga iniciada';
      case 'loaded':
        return 'Carga completada';
      case 'dispatched':
        return 'Despachado';
      case 'in_route':
        return 'En ruta';
      case 'at_destination':
        return 'Llego al destino';
      case 'unloading':
        return 'Descargando';
      case 'delivered':
        return 'Entregado';
      case 'delivery_failed':
        return 'Novedad';
      case 'returning':
        return 'En retorno';
      case 'arrived_back':
        return 'Llegada registrada';
      case 'pending_reassignment':
        return 'Pendiente de reasignacion';
      case 'cancelled':
        return 'Cancelado';
      default:
        return value ?? '';
    }
  }
}

class _EvidenceStrip extends StatelessWidget {
  const _EvidenceStrip({required this.evidences});

  final List<LogisticsEvidence> evidences;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: evidences.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final evidence = evidences[index];
          final url = evidence.url;
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 58,
              height: 58,
              color: Colors.grey.withOpacity(0.12),
              child: url != null && url.isNotEmpty
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          );
        },
      ),
    );
  }

  Widget _placeholder() {
    return Icon(
      Icons.image_outlined,
      size: 22,
      color: MyColors.secondyColorOpacity,
    );
  }
}
