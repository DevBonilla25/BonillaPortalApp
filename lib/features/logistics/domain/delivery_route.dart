import 'package:bonilla_portal/features/logistics/domain/logistics_event.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/domain/pickup_order.dart';

enum DeliveryRouteStatus {
  planned,
  inProgress,
  returningToWarehouse,
  atWarehouse,
  completed,
  cancelled,
}

extension DeliveryRouteStatusX on DeliveryRouteStatus {
  String get code => const [
    'planned',
    'in_progress',
    'returning_to_warehouse',
    'at_warehouse',
    'completed',
    'cancelled',
  ][index];
  String get label => const [
    'Planificada',
    'En progreso',
    'Retornando a bodega',
    'En bodega',
    'Completada',
    'Cancelada',
  ][index];
  static DeliveryRouteStatus parse(String? value) =>
      DeliveryRouteStatus.values.firstWhere(
        (item) => item.code == value,
        orElse: () => DeliveryRouteStatus.planned,
      );
}

enum DeliveryRouteAction { startReturn, arriveWarehouse, complete, cancel }

extension DeliveryRouteActionX on DeliveryRouteAction {
  String get code =>
      const ['start_return', 'arrive_warehouse', 'complete', 'cancel'][index];
  String get label => const [
    'Iniciar retorno a bodega',
    'Registrar llegada a bodega',
    'Finalizar ruta',
    'Cancelar ruta',
  ][index];
}

DeliveryRouteAction? actionForRouteStatus(DeliveryRouteStatus status) =>
    switch (status) {
      DeliveryRouteStatus.inProgress => DeliveryRouteAction.startReturn,
      DeliveryRouteStatus.returningToWarehouse =>
        DeliveryRouteAction.arriveWarehouse,
      DeliveryRouteStatus.atWarehouse => DeliveryRouteAction.complete,
      _ => null,
    };

class DeliveryRouteTicket {
  const DeliveryRouteTicket({required this.ticket, required this.sequence});
  final LogisticsTicket ticket;
  final int sequence;
  factory DeliveryRouteTicket.fromJson(Map<String, dynamic> json) {
    final nested = json['ticket'];
    return DeliveryRouteTicket(
      ticket: LogisticsTicket.fromJson(
        nested is Map ? Map<String, dynamic>.from(nested) : json,
      ),
      sequence: _int(
        json['sequence'] ??
            (json['pivot'] is Map ? json['pivot']['sequence'] : null),
      ),
    );
  }
}

enum DeliveryRouteTaskType { delivery, pickup }

class DeliveryRouteTask {
  const DeliveryRouteTask({
    required this.id,
    required this.type,
    required this.sequence,
    this.status = '',
    this.ticket,
    this.pickup,
    this.resolved,
    this.requiresDriverAction = true,
  });

  final String id;
  final String status;
  final DeliveryRouteTaskType type;
  final int sequence;
  final LogisticsTicket? ticket;
  final PickupOrder? pickup;
  final bool? resolved;
  final bool requiresDriverAction;

  factory DeliveryRouteTask.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? json['task_type'])?.toString();
    final pickupOrder = json['pickup_order'];
    final type = rawType == 'pickup' || (rawType == null && pickupOrder is Map)
        ? DeliveryRouteTaskType.pickup
        : DeliveryRouteTaskType.delivery;
    final ticket = json['ticket'];
    return DeliveryRouteTask(
      id: (json['id'] ?? json['task_id'] ?? '').toString(),
      type: type,
      sequence: _int(json['sequence']),
      status: (json['status'] ?? '').toString(),
      ticket: type == DeliveryRouteTaskType.delivery && ticket is Map
          ? LogisticsTicket.fromJson(Map<String, dynamic>.from(ticket))
          : null,
      pickup: type == DeliveryRouteTaskType.pickup && pickupOrder is Map
          ? PickupOrder.fromJson(Map<String, dynamic>.from(pickupOrder))
          : null,
      resolved: _nullableBool(json['is_resolved']),
      requiresDriverAction:
          _nullableBool(json['requires_driver_action']) ?? true,
    );
  }

  bool get isResolved {
    if (resolved != null) return resolved!;
    return type == DeliveryRouteTaskType.pickup
        ? pickup?.isCompleted == true ||
              const {'completed', 'cancelled', 'failed'}.contains(status)
        : const {
            'delivered',
            'returning',
            'arrived_back',
            'cancelled',
          }.contains(ticket?.status ?? status);
  }

  bool get isCompleted => isResolved;

  String get title => type == DeliveryRouteTaskType.pickup
      ? (pickup?.customerName.isNotEmpty == true
            ? pickup!.customerName
            : 'Retiro ${pickup?.code ?? id}')
      : (ticket?.customerName ?? ticket?.code ?? 'Entrega');

  String get address => type == DeliveryRouteTaskType.pickup
      ? pickup?.address ?? ''
      : ticket?.address ?? '';
}

class DeliveryRoute {
  const DeliveryRoute({
    required this.id,
    required this.status,
    this.code = '',
    this.vehicle = '',
    this.plannedStartAt,
    this.startedAt,
    this.returnStartedAt,
    this.arrivedWarehouseAt,
    this.completedAt,
    this.tickets = const [],
    this.tasks = const [],
    this.events = const [],
    this.novelties = const [],
    this.allowedActions = const [],
  });
  final String id, code, vehicle;
  final DeliveryRouteStatus status;
  final DateTime? plannedStartAt,
      startedAt,
      returnStartedAt,
      arrivedWarehouseAt,
      completedAt;
  final List<DeliveryRouteTicket> tickets;
  final List<DeliveryRouteTask> tasks;
  final List<LogisticsEvent> events;
  final List<Map<String, dynamic>> novelties;
  final List<DeliveryRouteAction> allowedActions;
  factory DeliveryRoute.fromJson(Map<String, dynamic> json) {
    final rawTickets = json['tickets'] ?? json['route_tickets'];
    final tickets = rawTickets is List
        ? rawTickets
              .whereType<Map>()
              .map(
                (e) =>
                    DeliveryRouteTicket.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
        : <DeliveryRouteTicket>[];
    tickets.sort((a, b) => a.sequence.compareTo(b.sequence));
    final rawTasks = json['tasks'];
    final tasks = rawTasks is List
        ? rawTasks
              .whereType<Map>()
              .map(
                (e) => DeliveryRouteTask.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
        : tickets
              .map(
                (item) => DeliveryRouteTask(
                  id: item.ticket.id ?? '',
                  type: DeliveryRouteTaskType.delivery,
                  sequence: item.sequence,
                  status: item.ticket.status ?? '',
                  ticket: item.ticket,
                ),
              )
              .toList();
    tasks.sort((a, b) => a.sequence.compareTo(b.sequence));
    return DeliveryRoute(
      id: (json['id'] ?? json['route_id'] ?? '').toString(),
      code: (json['code'] ?? json['number'] ?? json['name'] ?? '').toString(),
      status: DeliveryRouteStatusX.parse(json['status']?.toString()),
      vehicle: _name(json['vehicle']),
      plannedStartAt: _date(json['planned_start_at'] ?? json['scheduled_at']),
      startedAt: _date(json['started_at']),
      returnStartedAt: _date(json['return_started_at']),
      arrivedWarehouseAt: _date(json['arrived_warehouse_at']),
      completedAt: _date(json['completed_at']),
      tickets: tickets,
      tasks: tasks,
      events: _events(json['events']),
      novelties: _maps(json['novelties']),
      allowedActions: _actions(
        json['allowed_actions'] ?? json['allowed_events'],
      ),
    );
  }
  DeliveryRouteAction? get nextAction {
    final action = allowedActions.isNotEmpty
        ? allowedActions.first
        : actionForRouteStatus(status);
    if (action == DeliveryRouteAction.complete && nextPendingTask != null) {
      return null;
    }
    return action;
  }

  DeliveryRouteTask? get nextPendingTask {
    for (final task in tasks) {
      if (!task.isCompleted) return task;
    }
    return null;
  }

  DeliveryRouteTicket? get nextPendingTicket {
    for (final item in tickets) {
      if (!const {
        'delivered',
        'arrived_back',
        'cancelled',
      }.contains(item.ticket.status)) {
        return item;
      }
    }
    return null;
  }

  int get completedTasks => tasks.where((task) => task.isCompleted).length;
  int get deliveryCount =>
      tasks.where((task) => task.type == DeliveryRouteTaskType.delivery).length;
  int get pickupCount =>
      tasks.where((task) => task.type == DeliveryRouteTaskType.pickup).length;
}

bool? _nullableBool(dynamic value) {
  if (value is bool) return value;
  if (value == 1 || value == '1' || value == 'true') return true;
  if (value == 0 || value == '0' || value == 'false') return false;
  return null;
}

DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString())?.toLocal();
int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;
String _name(dynamic value) => value is Map
    ? (value['plate'] ?? value['name'] ?? value['code'] ?? '').toString()
    : value?.toString() ?? '';
List<LogisticsEvent> _events(dynamic value) => value is List
    ? value
          .whereType<Map>()
          .map((e) => LogisticsEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList()
    : const [];
List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];
List<DeliveryRouteAction> _actions(dynamic value) {
  if (value is! List) return const [];
  final codes = value.map(
    (item) => item is Map
        ? (item['value'] ?? item['event'] ?? item['type'])?.toString()
        : item.toString(),
  );
  return DeliveryRouteAction.values
      .where((action) => codes.contains(action.code))
      .toList();
}
