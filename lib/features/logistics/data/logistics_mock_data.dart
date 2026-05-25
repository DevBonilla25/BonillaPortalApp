import 'package:bonilla_portal/features/logistics/domain/logistics_event.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_product.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class LogisticsMockData {
  const LogisticsMockData._();

  static const tickets = <LogisticsTicket>[
    LogisticsTicket(
      id: '1',
      code: 'TCK-000124',
      status: 'En ruta',
      priority: 'Alta',
      customerName: 'Constructora El Progreso',
      customerPhone: '0990001122',
      address: 'Av. Amazonas y Naciones Unidas',
      reference: 'Ingreso por garita norte',
      zone: 'Zona Norte',
      observations: 'Entregar antes de mediodia.',
      assignedRole: 'Chofer',
      products: [
        LogisticsProduct(code: 'CEM-001', name: 'Cemento Holcim', quantity: 20, unit: 'sacos'),
        LogisticsProduct(code: 'VAR-012', name: 'Varilla 12mm', quantity: 15, unit: 'unid.'),
        LogisticsProduct(code: 'ARE-002', name: 'Arena fina', quantity: 2, unit: 'm3'),
      ],
      events: [
        LogisticsEvent(status: 'Cargando', description: 'Carga iniciada en bodega'),
        LogisticsEvent(status: 'Despachado', description: 'Ticket despachado'),
        LogisticsEvent(status: 'En ruta', description: 'Chofer salio a ruta'),
      ],
    ),
    LogisticsTicket(
      id: '2',
      code: 'TCK-000125',
      status: 'En preparacion',
      priority: 'Media',
      customerName: 'Ferreteria Nacional',
      customerPhone: '0982223344',
      address: 'Av. 6 de Diciembre y Colon',
      reference: 'Local esquinero',
      zone: 'Zona Centro',
      observations: 'Cliente solicita validar cantidades antes de cargar.',
      assignedRole: 'Auxiliar de bodega',
      products: [
        LogisticsProduct(code: 'TUB-050', name: 'Tubo PVC 1/2', quantity: 40, unit: 'unid.'),
        LogisticsProduct(code: 'COD-090', name: 'Codo PVC 90 grados', quantity: 24, unit: 'unid.'),
        LogisticsProduct(code: 'PEG-001', name: 'Pega PVC', quantity: 8, unit: 'unid.'),
      ],
      events: [
        LogisticsEvent(status: 'Preparacion iniciada', description: 'Auxiliar inicio preparacion'),
      ],
    ),
    LogisticsTicket(
      id: '3',
      code: 'TCK-000126',
      status: 'Cargando',
      priority: 'Alta',
      customerName: 'Hospital Metropolitano',
      customerPhone: '0975556677',
      address: 'Av. Mariana de Jesus',
      reference: 'Recepcion de mantenimiento',
      zone: 'Zona Sur',
      observations: 'Material sensible. Confirmar receptor.',
      assignedRole: 'Auxiliar de bodega',
      products: [
        LogisticsProduct(code: 'PIN-010', name: 'Pintura blanca galon', quantity: 12, unit: 'gal.'),
        LogisticsProduct(code: 'BRO-002', name: 'Brocha 2 pulgadas', quantity: 20, unit: 'unid.'),
      ],
      events: [
        LogisticsEvent(status: 'Preparado', description: 'Productos preparados'),
        LogisticsEvent(status: 'Cargando', description: 'Carga en progreso'),
      ],
    ),
    LogisticsTicket(
      id: '4',
      code: 'TCK-000127',
      status: 'Con novedad',
      priority: 'Urgente',
      customerName: 'Banco Pichincha Suc. Norte',
      customerPhone: '0961112233',
      address: 'Av. Naciones Unidas y Shyris',
      reference: 'Subsuelo 1',
      zone: 'Zona Norte',
      observations: 'Novedad por faltante de un producto.',
      assignedRole: 'Chofer',
      products: [
        LogisticsProduct(code: 'CHA-006', name: 'Chapa seguridad', quantity: 6, unit: 'unid.'),
        LogisticsProduct(code: 'CER-009', name: 'Cerradura oficina', quantity: 2, unit: 'unid.'),
      ],
      events: [
        LogisticsEvent(status: 'Novedad', description: 'Producto pendiente de reposicion'),
      ],
    ),
    LogisticsTicket(
      id: '5',
      code: 'TCK-000128',
      status: 'Entregado',
      priority: 'Baja',
      customerName: 'Distribuidora Andina',
      customerPhone: '0953337788',
      address: 'Av. Galo Plaza Lasso',
      reference: 'Bodega posterior',
      zone: 'Zona Valle',
      observations: 'Entrega completada.',
      assignedRole: 'Chofer',
      products: [
        LogisticsProduct(code: 'TOR-100', name: 'Tornillo galvanizado', quantity: 100, unit: 'unid.'),
        LogisticsProduct(code: 'ARA-100', name: 'Arandela plana', quantity: 100, unit: 'unid.'),
      ],
      events: [
        LogisticsEvent(status: 'En ruta', description: 'Chofer en ruta'),
        LogisticsEvent(status: 'Entregado', description: 'Pedido entregado al cliente'),
      ],
    ),
  ];

  static LogisticsTicket? findById(String id) {
    for (final ticket in tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }
}
