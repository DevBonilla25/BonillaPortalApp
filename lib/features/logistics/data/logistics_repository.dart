import 'package:dio/dio.dart';

import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class LogisticsRepository {
  LogisticsRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<LogisticsTicket>> getAssignedTickets({
    required String userId,
    required String role,
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final res = await _dio.get(
        LogisticsApiPaths.tickets,
        queryParameters: {
          'page': page,
          'per_page': pageSize,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      final tickets = _ticketListFrom(res.data);
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudieron cargar tickets'));
      }
      return tickets;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'No se pudieron cargar tickets');
    }
  }

  Future<LogisticsTicket?> getTicketById(String ticketId) async {
    if (ticketId.isEmpty) return null;
    try {
      final res = await _dio.get(LogisticsApiPaths.ticketDetail(ticketId));
      final data = _payloadMap(res.data);
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudo cargar el ticket'));
      }
      if (data == null) return null;
      return LogisticsTicket.fromJson(data);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'No se pudo cargar el ticket');
    }
  }

  Future<LogisticsTicket?> changeStatus({
    required String ticketId,
    required String status,
    double? latitude,
    double? longitude,
    double? accuracy,
    String connectionStatus = 'online',
    String? localEventId,
    String? description,
    Map<String, dynamic> metadata = const {},
  }) async {
    if (ticketId.isEmpty || status.isEmpty) return null;
    try {
      final res = await _dio.post(
        LogisticsApiPaths.changeStatus(ticketId),
        data: {
          'status': status,
          'latitude': latitude,
          'longitude': longitude,
          'accuracy': accuracy,
          'occurred_at': _nowUtcIso(),
          'connection_status': connectionStatus,
          'local_event_id': localEventId ?? _localEventId(ticketId),
          'description': description ?? _statusDescription(status),
          'metadata': metadata,
        }..removeWhere((_, value) => value == null),
      );
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudo cambiar estado'));
      }
      final data = _payloadMap(res.data);
      if (data == null) return await getTicketById(ticketId);
      return LogisticsTicket.fromJson(data);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'No se pudo cambiar estado');
    }
  }

  List<LogisticsTicket> _ticketListFrom(dynamic data) {
    final list = _payloadList(data);
    return list
        .whereType<Map>()
        .map((e) => LogisticsTicket.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<dynamic> _payloadList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final payload = map['data'] ?? map['items'] ?? map['tickets'];
      if (payload is List) return payload;
    }
    return const [];
  }

  Map<String, dynamic>? _payloadMap(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final payload = map['data'] ?? map['ticket'];
      if (payload is Map) return Map<String, dynamic>.from(payload);
      return map;
    }
    return null;
  }

  String _localEventId(String ticketId) {
    return 'evt-$ticketId-${DateTime.now().microsecondsSinceEpoch}';
  }

  String _nowUtcIso() {
    return DateTime.now().toUtc().toIso8601String();
  }

  String _statusDescription(String status) {
    return 'Cambio de estado a ${_statusLabel(status)} desde app';
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'created':
        return 'Creado';
      case 'sent_to_warehouse':
        return 'Enviado a bodega';
      case 'assigned_to_warehouse':
        return 'Asignado a bodega';
      case 'picking':
        return 'Preparacion';
      case 'loading':
        return 'Carga iniciada';
      case 'loaded':
        return 'Carga completada';
      case 'dispatched':
        return 'Despachado';
      case 'in_route':
        return 'En ruta';
      case 'delivered':
        return 'Entregado';
      case 'delivery_failed':
        return 'Novedad';
      case 'returning':
        return 'En retorno';
      case 'arrived_back':
        return 'Llegada registrada';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  String _errorMessage(dynamic data, String fallback) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final message = map['message'] ?? map['detail'] ?? map['error'];
      if (message is String && message.isNotEmpty) return message;
    }
    return fallback;
  }
}
