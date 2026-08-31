class PickupOrder {
  const PickupOrder({
    required this.id,
    required this.status,
    this.code = '',
    this.customerName = '',
    this.address = '',
    this.notes = '',
    this.sequence = 0,
    this.allowedActions = const [],
  });

  final String id;
  final String code;
  final String status;
  final String customerName;
  final String address;
  final String notes;
  final int sequence;
  final List<String> allowedActions;

  factory PickupOrder.fromJson(Map<String, dynamic> json) {
    return PickupOrder(
      id: (json['id'] ?? json['pickup_order_id'] ?? '').toString(),
      code: (json['code'] ?? json['number'] ?? '').toString(),
      status: (json['status'] ?? 'assigned').toString(),
      customerName: _name(json['customer'] ?? json['supplier'])
          .ifEmpty((json['customer_name'] ?? json['contact_name'] ?? '').toString()),
      address: (json['pickup_address'] ?? json['address'] ?? '').toString(),
      notes: (json['notes'] ?? json['observations'] ?? '').toString(),
      sequence: int.tryParse(json['sequence']?.toString() ?? '') ?? 0,
      allowedActions: _strings(json['allowed_actions'] ?? json['allowed_events']),
    );
  }

  String? get nextAction {
    if (allowedActions.isNotEmpty) return allowedActions.first;
    return switch (status) {
      'assigned' || 'pending' => 'start_trip',
      'en_route' || 'on_the_way' => 'arrive_pickup',
      'at_pickup' || 'arrived' => 'start_loading',
      'loading' => 'complete_pickup',
      'picked_up' || 'completed_pickup' => 'start_warehouse_transfer',
      'transporting_to_warehouse' => null,
      _ => null,
    };
  }

  bool get isCompleted => const {
        'transporting_to_warehouse',
        'warehouse_received',
        'completed',
        'cancelled',
        'failed',
      }.contains(status);
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

String _name(dynamic value) {
  if (value is Map) {
    return (value['name'] ?? value['business_name'] ?? '').toString();
  }
  return value?.toString() ?? '';
}

List<String> _strings(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((item) => item is Map
          ? (item['value'] ?? item['action'] ?? item['type']).toString()
          : item.toString())
      .where((item) => item.isNotEmpty)
      .toList();
}
