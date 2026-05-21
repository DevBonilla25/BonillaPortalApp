/// Vista de ticket para el listado del dashboard (diseño / mock).
class DashboardTicketItem {
  const DashboardTicketItem({
    required this.code,
    required this.customerName,
    required this.address,
    required this.zone,
    required this.status,
    required this.productCount,
    this.id,
  });

  final String? id;
  final String code;
  final String customerName;
  final String address;
  final String zone;
  final String status;
  final int productCount;

  String get tabKey {
    final s = status.toLowerCase();
    if (s.contains('entregado')) return 'entregados';
    if (s.contains('ruta')) return 'en_ruta';
    return 'asignados';
  }
}

/// Contadores del encabezado superior.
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
}
