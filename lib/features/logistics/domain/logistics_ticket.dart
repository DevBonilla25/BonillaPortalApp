import 'package:bonilla_portal/features/logistics/domain/logistics_event.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_product.dart';

class LogisticsTicket {
  const LogisticsTicket({
    this.id,
    this.code,
    this.status,
    this.statusLabel,
    this.mobileBucket,
    this.allowedNextStatuses = const [],
    this.priority,
    this.priorityLabel,
    this.customerName,
    this.customerPhone,
    this.customerPhone2,
    this.address,
    this.reference,
    this.zone,
    this.warehouse,
    this.vehicle,
    this.itemsCount = 0,
    this.observations,
    this.guideImageUrl,
    this.assignedUserId,
    this.assignedRole,
    this.assignedAt,
    this.dispatchedAt,
    this.arrivedDestinationAt,
    this.unloadingAt,
    this.deliveredAt,
    this.returnedAt,
    this.warehouseReceivedAt,
    this.closedAt,
    this.updatedAt,
    this.createdAt,
    this.products = const [],
    this.events = const [],
  });

  final String? id;
  final String? code;
  final String? status;
  final String? statusLabel;
  final String? mobileBucket;
  final List<LogisticsAllowedStatus> allowedNextStatuses;
  final String? priority;
  final String? priorityLabel;
  final String? customerName;
  final String? customerPhone;
  final String? customerPhone2;
  final String? address;
  final String? reference;
  final String? zone;
  final String? warehouse;
  final String? vehicle;
  final int itemsCount;
  final String? observations;
  final String? guideImageUrl;
  final String? assignedUserId;
  final String? assignedRole;
  final DateTime? assignedAt;
  final DateTime? dispatchedAt;
  final DateTime? arrivedDestinationAt;
  final DateTime? unloadingAt;
  final DateTime? deliveredAt;
  final DateTime? returnedAt;
  final DateTime? warehouseReceivedAt;
  final DateTime? closedAt;
  final DateTime? updatedAt;
  final DateTime? createdAt;
  final List<LogisticsProduct> products;
  final List<LogisticsEvent> events;

  factory LogisticsTicket.fromJson(Map<String, dynamic> json) {
    return LogisticsTicket(
      id: _toString(json['id'] ?? json['ticketId'] ?? json['ticket_id']),
      code: _toString(json['code'] ??
          json['codigo'] ??
          json['ticketNumber'] ??
          json['ticket_code']),
      status: _toString(json['status'] ?? json['estado']),
      statusLabel: _toString(json['statusLabel'] ?? json['status_label']),
      mobileBucket: _toString(json['mobile_bucket']),
      allowedNextStatuses: _allowedStatusesFrom(json['allowed_next_statuses']),
      priority: _toString(json['priority'] ?? json['prioridad']),
      priorityLabel: _toString(json['priority_label']),
      customerName: _toString(json['customerName'] ??
          json['customer_name'] ??
          json['cliente'] ??
          json['clientName']),
      customerPhone: _toString(json['customer_phone'] ?? json['telefono']),
      customerPhone2: _toString(json['customer_phone_2']),
      address: _toString(json['delivery_address'] ?? json['direccion']),
      reference: _toString(json['delivery_reference'] ?? json['referencia']),
      zone: _zoneNameFrom(json['zone'] ?? json['zona']),
      warehouse: _nameFrom(json['warehouse']),
      vehicle: _nameFrom(json['vehicle']),
      itemsCount: _toInt(json['items_count']),
      observations: _toString(json['observations'] ?? json['observaciones']),
      guideImageUrl: _toString(json['guideImageUrl'] ??
          json['guide_image_url'] ??
          json['guiaUrl'] ??
          json['imageUrl']),
      assignedUserId: _toString(json['assignedUserId'] ?? json['assigned_user_id']),
      assignedRole: _toString(json['assignedRole'] ?? json['assigned_role']),
      assignedAt: _toDate(json['assigned_at']),
      dispatchedAt: _toDate(json['dispatched_at']),
      arrivedDestinationAt: _toDate(json['arrived_destination_at']),
      unloadingAt: _toDate(json['unloading_at']),
      deliveredAt: _toDate(json['delivered_at']),
      returnedAt: _toDate(json['returned_at']),
      warehouseReceivedAt: _toDate(json['warehouse_received_at']),
      closedAt: _toDate(json['closed_at']),
      updatedAt: _toDate(json['updated_at']),
      createdAt: _toDate(json['createdAt'] ?? json['created_at']),
      products: _productsFrom(json['products'] ?? json['productos'] ?? json['items']),
      events: _eventsFrom(json['events'] ?? json['eventos'] ?? json['timeline']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'status': status,
        'statusLabel': statusLabel,
        'mobileBucket': mobileBucket,
        'allowedNextStatuses':
            allowedNextStatuses.map((status) => status.toJson()).toList(),
        'priority': priority,
        'priorityLabel': priorityLabel,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerPhone2': customerPhone2,
        'address': address,
        'reference': reference,
        'zone': zone,
        'warehouse': warehouse,
        'vehicle': vehicle,
        'itemsCount': itemsCount,
        'observations': observations,
        'guideImageUrl': guideImageUrl,
        'assignedUserId': assignedUserId,
        'assignedRole': assignedRole,
        'assignedAt': assignedAt?.toIso8601String(),
        'dispatchedAt': dispatchedAt?.toIso8601String(),
        'arrivedDestinationAt': arrivedDestinationAt?.toIso8601String(),
        'unloadingAt': unloadingAt?.toIso8601String(),
        'deliveredAt': deliveredAt?.toIso8601String(),
        'returnedAt': returnedAt?.toIso8601String(),
        'warehouseReceivedAt': warehouseReceivedAt?.toIso8601String(),
        'closedAt': closedAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'createdAt': createdAt?.toIso8601String(),
        'products': products.map((p) => p.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
      };

  String get displayStatus => statusLabel ?? status ?? '';

  static List<LogisticsProduct> _productsFrom(dynamic data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => LogisticsProduct.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static List<LogisticsEvent> _eventsFrom(dynamic data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => LogisticsEvent.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static List<LogisticsAllowedStatus> _allowedStatusesFrom(dynamic data) {
    if (data is! List) return const [];
    return data.map((e) {
      if (e is Map) {
        return LogisticsAllowedStatus.fromJson(Map<String, dynamic>.from(e));
      }
      final value = e.toString();
      return LogisticsAllowedStatus(value: value, label: value);
    }).where((e) => e.value.isNotEmpty).toList();
  }

  static String? _toString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static String? _zoneNameFrom(dynamic value) {
    return _nameFrom(value);
  }

  static String? _nameFrom(dynamic value) {
    if (value == null) return null;
    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      return _toString(
        map['name'] ??
            map['nombre'] ??
            map['label'] ??
            map['plate'] ??
            map['code'] ??
            map['id'],
      );
    }
    return _toString(value);
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}

class LogisticsAllowedStatus {
  const LogisticsAllowedStatus({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  factory LogisticsAllowedStatus.fromJson(Map<String, dynamic> json) {
    final value = json['value']?.toString() ?? '';
    return LogisticsAllowedStatus(
      value: value,
      label: json['label']?.toString() ?? value,
    );
  }

  Map<String, dynamic> toJson() => {
        'value': value,
        'label': label,
      };
}
