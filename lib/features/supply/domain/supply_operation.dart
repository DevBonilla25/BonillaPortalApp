class SupplyOperation {
  const SupplyOperation({
    required this.id,
    required this.code,
    required this.status,
    this.origin = '',
    this.destination = '',
    this.plantName = '',
    this.vehicle = '',
    this.material = '',
    this.observations = '',
    this.scheduledDeparture,
    this.scheduledArrival,
    this.startedAt,
    this.finishedAt,
    this.transitions = const [],
    this.incidents = const [],
    this.attachments = const [],
  });

  final String id;
  final String code;
  final String status;
  final String origin;
  final String destination;
  final String plantName;
  final String vehicle;
  final String material;
  final String observations;
  final DateTime? scheduledDeparture;
  final DateTime? scheduledArrival;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final List<SupplyTransition> transitions;
  final List<SupplyIncident> incidents;
  final List<SupplyAttachment> attachments;

  bool get isFinished => status == 'completed' || status == 'cancelled';
  bool get hasPlantExitDocument => attachments.any(
        (item) => item.collection == 'plant_exit_document',
      );
  SupplyAction? get nextAction => SupplyAction.forStatus(status);

  factory SupplyOperation.fromJson(Map<String, dynamic> json) {
    final origin = _map(json['origin']);
    final plant = _map(json['plant'] ?? json['destination']);
    final vehicle = _map(json['vehicle'] ?? json['truck']);
    return SupplyOperation(
      id: _text(json['id'] ?? json['uuid']),
      code: _text(json['code'] ?? json['number'] ?? json['reference'] ?? json['id']),
      status: _text(json['status'] ?? json['state']).toLowerCase(),
      origin: _place(origin, json['origin_name'] ?? json['origin']),
      destination: _place(plant, json['destination_name'] ?? json['destination']),
      plantName: _text(plant?['name'] ?? json['plant_name']),
      vehicle: _text(vehicle?['plate'] ?? vehicle?['license_plate'] ??
          json['vehicle_plate'] ?? json['vehicle']),
      material: _text(json['material'] ?? json['product'] ?? json['load_description']),
      observations: _text(json['observations'] ?? json['observation'] ?? json['notes']),
      scheduledDeparture: _date(json['scheduled_departure_at'] ??
          json['scheduled_departure'] ?? json['departure_at']),
      scheduledArrival: _date(json['scheduled_arrival_at'] ??
          json['scheduled_arrival'] ?? json['arrival_at']),
      startedAt: _date(json['started_at'] ??
          json['actual_departure_at'] ??
          json['departure_started_at']),
      finishedAt: _date(json['completed_at'] ??
          json['cancelled_at'] ??
          json['finished_at']),
      transitions: _list(json['transitions'] ?? json['timeline'])
          .map(SupplyTransition.fromJson)
          .toList(),
      incidents: _list(json['incidents'])
          .map(SupplyIncident.fromJson)
          .toList(),
      attachments: _list(json['attachments'] ?? json['media'])
          .map(SupplyAttachment.fromJson)
          .toList(),
    );
  }

  static String _place(Map<String, dynamic>? map, dynamic fallback) => _text(
        map?['address'] ?? map?['name'] ?? map?['label'] ?? fallback,
      );
}

class SupplyTransition {
  const SupplyTransition({required this.status, this.occurredAt});
  final String status;
  final DateTime? occurredAt;

  factory SupplyTransition.fromJson(Map<String, dynamic> json) => SupplyTransition(
        status: _text(json['to_status'] ?? json['status'] ?? json['state']),
        occurredAt: _date(json['occurred_at'] ?? json['created_at']),
      );
}

class SupplyIncident {
  const SupplyIncident({required this.description, this.createdAt});
  final String description;
  final DateTime? createdAt;

  factory SupplyIncident.fromJson(Map<String, dynamic> json) => SupplyIncident(
        description: _text(json['description'] ?? json['message'] ?? json['type']),
        createdAt: _date(json['created_at'] ?? json['occurred_at']),
      );
}

class SupplyAttachment {
  const SupplyAttachment({
    required this.id,
    required this.name,
    required this.collection,
    this.url = '',
  });
  final String id;
  final String name;
  final String collection;
  final String url;

  factory SupplyAttachment.fromJson(Map<String, dynamic> json) => SupplyAttachment(
        id: _text(json['id'] ?? json['uuid']),
        name: _text(json['name'] ?? json['file_name'] ?? json['original_name']),
        collection: _text(json['collection'] ?? json['collection_name']),
        url: _text(json['url'] ?? json['original_url']),
      );
}

class SupplyAction {
  const SupplyAction(this.key, this.label, this.nextStatus);
  final String key;
  final String label;
  final String nextStatus;

  static const _actions = <String, SupplyAction>{
    'planned': SupplyAction('start_trip', 'Iniciar viaje', 'traveling_to_plant'),
    'traveling_to_plant': SupplyAction('arrive_plant', 'Llegué a planta', 'arrived_at_plant'),
    'arrived_at_plant': SupplyAction('start_queue', 'Iniciar cola', 'in_queue'),
    'in_queue': SupplyAction('enter_plant', 'Ingresar a planta', 'entered_plant'),
    'entered_plant': SupplyAction('start_loading', 'Iniciar carga', 'loading'),
    'loading': SupplyAction('finish_loading', 'Finalizar carga', 'loaded'),
    'loaded': SupplyAction('start_return', 'Iniciar retorno', 'returning_to_origin'),
    'returning_to_origin': SupplyAction('arrive_origin', 'Llegué al origen', 'arrived_at_origin'),
    'arrived_at_origin': SupplyAction('start_unloading', 'Iniciar descarga', 'unloading'),
    'unloading': SupplyAction('finish_unloading', 'Finalizar descarga', 'completed'),
  };

  static SupplyAction? forStatus(String status) => _actions[status];
}

const supplyStatusOrder = <String>[
  'planned',
  'traveling_to_plant',
  'arrived_at_plant',
  'in_queue',
  'entered_plant',
  'loading',
  'loaded',
  'returning_to_origin',
  'arrived_at_origin',
  'unloading',
  'completed',
];

String supplyStatusLabel(String status) => switch (status) {
      'planned' => 'Planificada',
      'traveling_to_plant' => 'Viajando a planta',
      'arrived_at_plant' => 'Llegó a planta',
      'in_queue' => 'En cola',
      'entered_plant' => 'Ingresó a planta',
      'loading' => 'Cargando',
      'loaded' => 'Cargado',
      'returning_to_origin' => 'Retornando al origen',
      'arrived_at_origin' => 'Llegó al origen',
      'unloading' => 'Descargando',
      'completed' => 'Completada',
      'cancelled' => 'Cancelada',
      _ => status,
    };

List<Map<String, dynamic>> _list(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

Map<String, dynamic>? _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;
String _text(dynamic value) => value?.toString() ?? '';
DateTime? _date(dynamic value) => DateTime.tryParse(_text(value));
