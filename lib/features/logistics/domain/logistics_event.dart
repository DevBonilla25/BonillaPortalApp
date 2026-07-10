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
      evidences: _evidencesFrom(json),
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

  static List<LogisticsEvidence> _evidencesFrom(Map<String, dynamic> json) {
    final data = json['evidences'] ?? json['evidencias'];
    if (data is List) {
      return data
          .whereType<Map>()
          .expand((e) => _evidencesFromMap(Map<String, dynamic>.from(e)))
          .toList();
    }

    final photos = json['photos'];
    if (photos is List) {
      return photos
          .map((photo) {
            if (photo is Map) {
              return LogisticsEvidence.fromJson(Map<String, dynamic>.from(photo));
            }
            return LogisticsEvidence(
              url: photo?.toString(),
              type: json['type']?.toString(),
            );
          })
          .where((evidence) => (evidence.url ?? '').isNotEmpty)
          .toList();
    }

    final photoUrl = _toString(json['photo_url'] ?? json['photoUrl']);
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return [LogisticsEvidence(url: photoUrl, type: json['type']?.toString())];
    }

    return const [];
  }

  static List<LogisticsEvidence> _evidencesFromMap(Map<String, dynamic> json) {
    final photos = json['photos'];
    if (photos is List) {
      return photos
          .map((photo) {
            if (photo is Map) {
              return LogisticsEvidence.fromJson(Map<String, dynamic>.from(photo));
            }
            return LogisticsEvidence(
              id: _toString(json['id']),
              type: _toString(json['type']),
              url: photo?.toString(),
              createdAt: _toDate(json['created_at'] ?? json['createdAt']),
            );
          })
          .where((evidence) => (evidence.url ?? '').isNotEmpty)
          .toList();
    }
    return [LogisticsEvidence.fromJson(json)];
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
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
