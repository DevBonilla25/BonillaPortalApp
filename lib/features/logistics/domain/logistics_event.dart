import 'package:bonilla_portal/features/logistics/domain/logistics_evidence.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_location.dart';

class LogisticsEvent {
  const LogisticsEvent({
    this.id,
    this.localEventId,
    this.ticketId,
    this.type,
    this.status,
    this.previousStatus,
    this.newStatus,
    this.description,
    this.observation,
    this.userId,
    this.userName,
    this.createdAt,
    this.location,
    this.evidences = const [],
  });

  final String? id;
  final String? localEventId;
  final String? ticketId;
  final String? type;
  final String? status;
  final String? previousStatus;
  final String? newStatus;
  final String? description;
  final String? observation;
  final String? userId;
  final String? userName;
  final DateTime? createdAt;
  final LogisticsLocation? location;
  final List<LogisticsEvidence> evidences;

  factory LogisticsEvent.fromJson(Map<String, dynamic> json) {
    return LogisticsEvent(
      id: _toString(json['id']),
      localEventId: _toString(json['localEventId'] ?? json['local_event_id']),
      ticketId: _toString(json['ticketId'] ?? json['ticket_id']),
      type: _toString(json['type'] ?? json['event'] ?? json['event_type']),
      status: _toString(json['status'] ?? json['estado']),
      previousStatus: _toString(json['previousStatus'] ??
          json['previous_status'] ??
          json['old_status'] ??
          json['from_status']),
      newStatus: _toString(json['newStatus'] ??
          json['new_status'] ??
          json['to_status'] ??
          json['status']),
      description: _toString(json['description'] ?? json['descripcion']),
      observation: _toString(json['observation'] ?? json['observacion']),
      userId: _toString(json['userId'] ?? json['user_id']),
      userName: _userNameFrom(json),
      createdAt: _toDate(json['occurredAt'] ??
          json['occurred_at'] ??
          json['recordedAt'] ??
          json['recorded_at'] ??
          json['createdAt'] ??
          json['created_at']),
      location: json['location'] is Map
          ? LogisticsLocation.fromJson(Map<String, dynamic>.from(json['location']))
          : null,
      evidences: _evidencesFrom(json['evidences'] ?? json['evidencias']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'localEventId': localEventId,
        'ticketId': ticketId,
        'type': type,
        'status': status,
        'previousStatus': previousStatus,
        'newStatus': newStatus,
        'description': description,
        'observation': observation,
        'userId': userId,
        'userName': userName,
        'createdAt': createdAt?.toIso8601String(),
        'location': location?.toJson(),
        'evidences': evidences.map((e) => e.toJson()).toList(),
      };

  static List<LogisticsEvidence> _evidencesFrom(dynamic data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => LogisticsEvidence.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static String? _toString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static String? _userNameFrom(Map<String, dynamic> json) {
    final direct = _toString(json['userName'] ?? json['user_name']);
    if (direct != null && direct.isNotEmpty) return direct;

    final user = json['user'];
    if (user is Map) {
      final map = Map<String, dynamic>.from(user);
      final name = _toString(map['name'] ?? map['fullName'] ?? map['full_name']);
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
