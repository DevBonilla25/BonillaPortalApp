class VehicleMaintenanceOrder {
  VehicleMaintenanceOrder.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      folio = json['folio']?.toString() ?? '',
      state = json['state']?.toString() ?? '',
      requestDate = _localDate(json['request_date']?.toString()),
      plate = json['plate']?.toString() ?? '',
      description = json['description']?.toString() ?? '';

  final int id;
  final String folio;
  final String state;
  final DateTime? requestDate;
  final String plate;
  final String description;

  static DateTime? _localDate(String? value) {
    if (value == null) return null;
    final raw = value.trim();
    final date = DateTime.tryParse(raw);
    if (date == null) return null;
    // Laravel may omit the timezone suffix on UTC timestamps.
    return (date.isUtc ? date : DateTime.tryParse('${raw}Z'))?.toLocal();
  }

  String get stateLabel => switch (state.trim().toLowerCase()) {
    'draft' => 'Borrador',
    'reported' => 'Reportada',
    'pending' => 'Pendiente',
    'assigned' => 'Asignada',
    'approved' => 'Aprobada',
    'scheduled' => 'Programada',
    'in_progress' => 'En progreso',
    'done' || 'completed' => 'Completada',
    'cancel' || 'cancelled' || 'canceled' => 'Cancelada',
    'closed' => 'Cerrada',
    'rejected' => 'Rechazada',
    _ => 'Estado desconocido',
  };
}
