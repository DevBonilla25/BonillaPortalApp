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
  });

  final String? id;
  final String code;
  final String customerName;
  final String address;
  final String zone;
  final String status;
  final int productCount;
  final String? statusCode;

  factory DashboardTicketItem.fromLogisticsTicket(LogisticsTicket ticket) {
    return DashboardTicketItem(
      id: ticket.id,
      code: ticket.code ?? 'Ticket ${ticket.id ?? ''}',
      customerName: ticket.customerName ?? 'Cliente sin nombre',
      address: ticket.address ?? '',
      zone: ticket.zone ?? '',
      status: ticket.displayStatus,
      statusCode: ticket.status,
      productCount: ticket.products.length,
    );
  }

  String get tabKey {
    final code = (statusCode ?? '').toLowerCase();
    if (code == 'delivered') return 'entregados';
    if (code == 'in_route') return 'en_ruta';

    final s = status.toLowerCase();
    if (s.contains('entregado') || s == 'delivered') return 'entregados';
    if (s.contains('ruta') || s == 'in_route') return 'en_ruta';
    return 'asignados';
  }
}

class DashboardTicketSummary {
  const DashboardTicketSummary({
    required this.asignados,
    required this.enRuta,
    required this.entregados,
    required this.pendienteSync,
  });

  final int asignados;
  final int enRuta;
  final int entregados;
  final int pendienteSync;

  factory DashboardTicketSummary.fromTickets(List<LogisticsTicket> tickets) {
    final items = tickets.map(DashboardTicketItem.fromLogisticsTicket).toList();
    return DashboardTicketSummary(
      asignados: items.where((item) => item.tabKey == 'asignados').length,
      enRuta: items.where((item) => item.tabKey == 'en_ruta').length,
      entregados: items.where((item) => item.tabKey == 'entregados').length,
      pendienteSync: 0,
    );
  }
}
