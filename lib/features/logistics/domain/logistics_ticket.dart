import 'package:bonilla_portal/features/logistics/domain/logistics_event.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_product.dart';

class LogisticsTicket {
  const LogisticsTicket({
    this.id,
    this.code,
    this.status,
    this.priority,
    this.customerName,
    this.customerPhone,
    this.address,
    this.reference,
    this.zone,
    this.observations,
    this.guideImageUrl,
    this.assignedUserId,
    this.assignedRole,
    this.createdAt,
    this.products = const [],
    this.events = const [],
  });

  final String? id;
  final String? code;
  final String? status;
  final String? priority;
  final String? customerName;
  final String? customerPhone;
  final String? address;
  final String? reference;
  final String? zone;
  final String? observations;
  final String? guideImageUrl;
  final String? assignedUserId;
  final String? assignedRole;
  final DateTime? createdAt;
  final List<LogisticsProduct> products;
  final List<LogisticsEvent> events;

  factory LogisticsTicket.fromJson(Map<String, dynamic> json) {
    return LogisticsTicket(
      id: _toString(json['id'] ?? json['ticketId'] ?? json['ticket_id']),
      code: _toString(json['code'] ?? json['codigo'] ?? json['ticketNumber']),
      status: _toString(json['status'] ?? json['estado']),
      priority: _toString(json['priority'] ?? json['prioridad']),
      customerName: _toString(json['customerName'] ??
          json['customer_name'] ??
          json['cliente'] ??
          json['clientName']),
      customerPhone: _toString(json['customerPhone'] ?? json['telefono']),
      address: _toString(json['address'] ?? json['direccion']),
      reference: _toString(json['reference'] ?? json['referencia']),
      zone: _toString(json['zone'] ?? json['zona']),
      observations: _toString(json['observations'] ?? json['observaciones']),
      guideImageUrl: _toString(json['guideImageUrl'] ??
          json['guide_image_url'] ??
          json['guiaUrl'] ??
          json['imageUrl']),
      assignedUserId: _toString(json['assignedUserId'] ?? json['assigned_user_id']),
      assignedRole: _toString(json['assignedRole'] ?? json['assigned_role']),
      createdAt: _toDate(json['createdAt'] ?? json['created_at']),
      products: _productsFrom(json['products'] ?? json['productos'] ?? json['items']),
      events: _eventsFrom(json['events'] ?? json['eventos'] ?? json['timeline']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'status': status,
        'priority': priority,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'address': address,
        'reference': reference,
        'zone': zone,
        'observations': observations,
        'guideImageUrl': guideImageUrl,
        'assignedUserId': assignedUserId,
        'assignedRole': assignedRole,
        'createdAt': createdAt?.toIso8601String(),
        'products': products.map((p) => p.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
      };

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

  static String? _toString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
