import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class DashboardTicketItem {
  const DashboardTicketItem({
    required this.code,
    required this.customerName,
    required this.address,
    required this.zone,
    required this.status,
    required this.productCount,
    this.id,
    this.statusCode,
    this.mobileBucket,
  });

  final String? id;
  final String code;
  final String customerName;
  final String address;
  final String zone;
  final String status;
  final int productCount;
  final String? statusCode;
  final String? mobileBucket;

  factory DashboardTicketItem.fromLogisticsTicket(LogisticsTicket ticket) {
    return DashboardTicketItem(
      id: ticket.id,
      code: ticket.code ?? 'Ticket ${ticket.id ?? ''}',
      customerName: ticket.customerName ?? 'Cliente sin nombre',
      address: ticket.address ?? '',
      zone: ticket.zone ?? '',
      status: ticket.displayStatus,
      statusCode: ticket.status,
      mobileBucket: ticket.mobileBucket,
      productCount: ticket.itemsCount,
    );
  }

  String get tabKey {
    final bucket = (mobileBucket ?? '').toLowerCase();
    if (bucket == 'assigned') return 'asignados';
    if (bucket == 'in_route') return 'en_ruta';
    if (bucket == 'issue') return 'novedades';

    final code = (statusCode ?? '').toLowerCase();
    if (code == 'in_route') return 'en_ruta';
    if (code == 'delivery_failed' || code == 'returning') return 'novedades';

    final s = status.toLowerCase();
    if (s.contains('ruta') || s == 'in_route') return 'en_ruta';
    if (s.contains('novedad') || s.contains('retorno')) return 'novedades';
    return 'asignados';
  }
}

class DashboardTicketSummary {
  const DashboardTicketSummary({
    required this.asignados,
    required this.enRuta,
    required this.novedades,
    required this.pendienteSync,
  });

  final int asignados;
  final int enRuta;
  final int novedades;
  final int pendienteSync;

  factory DashboardTicketSummary.fromTickets(List<LogisticsTicket> tickets) {
    final items = tickets.map(DashboardTicketItem.fromLogisticsTicket).toList();
    return DashboardTicketSummary(
      asignados: items.where((item) => item.tabKey == 'asignados').length,
      enRuta: items.where((item) => item.tabKey == 'en_ruta').length,
      novedades: items.where((item) => item.tabKey == 'novedades').length,
      pendienteSync: 0,
    );
  }
}
