class LocalPendingEvent {
  const LocalPendingEvent({
    required this.localEventId,
    required this.ticketId,
    required this.payload,
    this.status = 'pending',
    this.createdAt,
    this.lastError,
  });

  final String localEventId;
  final String ticketId;
  final Map<String, dynamic> payload;
  final String status;
  final DateTime? createdAt;
  final String? lastError;

  factory LocalPendingEvent.fromJson(Map<String, dynamic> json) {
    return LocalPendingEvent(
      localEventId: json['localEventId']?.toString() ??
          json['local_event_id']?.toString() ??
          '',
      ticketId: json['ticketId']?.toString() ?? json['ticket_id']?.toString() ?? '',
      payload: json['payload'] is Map
          ? Map<String, dynamic>.from(json['payload'])
          : <String, dynamic>{},
      status: json['status']?.toString() ?? 'pending',
      createdAt: _toDate(json['createdAt'] ?? json['created_at']),
      lastError: json['lastError']?.toString() ?? json['last_error']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'localEventId': localEventId,
        'ticketId': ticketId,
        'payload': payload,
        'status': status,
        'createdAt': createdAt?.toIso8601String(),
        'lastError': lastError,
      };

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
