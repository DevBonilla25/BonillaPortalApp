class DriverNotification {
  const DriverNotification({
    required this.id,
    this.type,
    this.title,
    this.body,
    this.ticketId,
    this.ticketCode,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String? type;
  final String? title;
  final String? body;
  final String? ticketId;
  final String? ticketCode;
  final DateTime? readAt;
  final DateTime? createdAt;

  bool get isRead => readAt != null;

  factory DriverNotification.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : <String, dynamic>{};
    return DriverNotification(
      id: (json['id'] ?? data['id'] ?? '').toString(),
      type: (json['type'] ?? data['type'])?.toString(),
      title: (json['title'] ?? data['title'])?.toString(),
      body: (json['body'] ?? data['body'] ?? json['message'])?.toString(),
      ticketId: (json['ticket_id'] ?? json['ticketId'] ?? data['ticket_id'])
          ?.toString(),
      ticketCode:
          (json['ticket_code'] ?? json['ticketCode'] ?? data['ticket_code'])
              ?.toString(),
      readAt: _toDate(json['read_at'] ?? json['readAt']),
      createdAt: _toDate(json['created_at'] ?? json['createdAt']),
    );
  }

  DriverNotification copyWith({DateTime? readAt}) {
    return DriverNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      ticketId: ticketId,
      ticketCode: ticketCode,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
