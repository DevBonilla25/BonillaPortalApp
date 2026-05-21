import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';

/// Datos de ejemplo para el diseño del dashboard hasta conectar el API.
class DashboardMockData {
  const DashboardMockData._();

  static const summary = DashboardTicketSummary(
    asignados: 4,
    enRuta: 1,
    entregados: 1,
    pendienteSync: 3,
  );

  static const pendingSyncEvents = 3;

  static const List<DashboardTicketItem> tickets = [
    DashboardTicketItem(
      id: '1',
      code: 'TCK-000124',
      customerName: 'Constructora El Progreso',
      address: 'Av. Amazonas y Naciones Unidas',
      zone: 'Zona Norte',
      status: 'En ruta',
      productCount: 3,
    ),
    DashboardTicketItem(
      id: '2',
      code: 'TCK-000125',
      customerName: 'Ferretería Nacional',
      address: 'Av. 6 de Diciembre y Colón',
      zone: 'Zona Centro',
      status: 'En preparación',
      productCount: 5,
    ),
    DashboardTicketItem(
      id: '3',
      code: 'TCK-000126',
      customerName: 'Hospital Metropolitano',
      address: 'Av. Mariana de Jesús',
      zone: 'Zona Sur',
      status: 'Cargando',
      productCount: 8,
    ),
    DashboardTicketItem(
      id: '4',
      code: 'TCK-000127',
      customerName: 'Banco Pichincha Suc. Norte',
      address: 'Av. Naciones Unidas y Shyris',
      zone: 'Zona Norte',
      status: 'Con novedad',
      productCount: 2,
    ),
    DashboardTicketItem(
      id: '5',
      code: 'TCK-000128',
      customerName: 'Distribuidora Andina',
      address: 'Av. Galo Plaza Lasso',
      zone: 'Zona Valle',
      status: 'Entregado',
      productCount: 4,
    ),
  ];

  static List<DashboardTicketItem> forTab(DashboardTicketTab tab) {
    switch (tab) {
      case DashboardTicketTab.asignados:
        return tickets.where((t) => t.tabKey == 'asignados').toList();
      case DashboardTicketTab.enRuta:
        return tickets.where((t) => t.tabKey == 'en_ruta').toList();
      case DashboardTicketTab.entregados:
        return tickets.where((t) => t.tabKey == 'entregados').toList();
      case DashboardTicketTab.todos:
        return tickets;
    }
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
