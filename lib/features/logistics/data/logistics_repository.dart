import 'package:dio/dio.dart';
import 'dart:convert';

import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_confirmation.dart';
import 'package:bonilla_portal/features/logistics/domain/driver_notification.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_novelty_reason.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class LogisticsRepository {
  LogisticsRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<LogisticsTicket>> getAssignedTickets({
    required String userId,
    required String role,
    String scope = 'active',
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    final pageResult = await getTicketsPage(
      userId: userId,
      role: role,
      scope: scope,
      status: status,
      page: page,
      pageSize: pageSize,
    );
    return pageResult.tickets;
  }

  Future<LogisticsTicketsPage> getTicketsPage({
    required String userId,
    required String role,
    String scope = 'active',
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final res = await _dio.get(
        LogisticsApiPaths.tickets,
        queryParameters: {
          'scope': scope,
          if (scope == 'history') ...{
            'page': page,
            'per_page': pageSize,
          },
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );

final prettyJson = const JsonEncoder.withIndent('  ').convert(res.data);

for (var i = 0; i < prettyJson.length; i += 800) {
  final end = (i + 800 < prettyJson.length) ? i + 800 : prettyJson.length;
  print(prettyJson.substring(i, end));
}
      final tickets = _ticketListFrom(res.data);
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudieron cargar tickets'));
      }
      return LogisticsTicketsPage(
        tickets: tickets,
        hasMoreData: scope == 'history' && _hasMoreData(res.data, page, tickets),
      );
    } on DioException catch (e) {
      throw Exception(
        _errorMessage(e.response?.data, e.message ?? 'No se pudieron cargar tickets'),
      );
    }
  }

  Future<List<DriverNotification>> getDriverNotifications({
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final res = await _dio.get(
        LogisticsApiPaths.driverNotifications,
        queryParameters: {
          'page': page,
          'per_page': pageSize,
        },
      );
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(
          _errorMessage(res.data, 'No se pudieron cargar notificaciones'),
        );
      }
      return _payloadList(res.data)
          .whereType<Map>()
          .map((e) => DriverNotification.fromJson(Map<String, dynamic>.from(e)))
          .where((notification) => notification.id.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      throw Exception(
        _errorMessage(
          e.response?.data,
          e.message ?? 'No se pudieron cargar notificaciones',
        ),
      );
    }
  }

  Future<void> markNotificationRead(String id) async {
    if (id.isEmpty) return;
    try {
      final res = await _dio.post(LogisticsApiPaths.markNotificationRead(id));
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudo marcar leida'));
      }
    } on DioException catch (e) {
      throw Exception(
        _errorMessage(e.response?.data, e.message ?? 'No se pudo marcar leida'),
      );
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
      throw Exception(
        _errorMessage(e.response?.data, e.message ?? 'No se pudo cargar el ticket'),
      );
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
      throw Exception(
        _errorMessage(e.response?.data, e.message ?? 'No se pudo cambiar estado'),
      );
    }
  }

  Future<List<LogisticsNoveltyReason>> getNoveltyReasons() async {
    try {
      final res = await _dio.get(LogisticsApiPaths.noveltyReasons);
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudieron cargar novedades'));
      }
      return _payloadList(res.data)
          .whereType<Map>()
          .map((e) => LogisticsNoveltyReason.fromJson(Map<String, dynamic>.from(e)))
          .where((reason) => reason.id.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      throw Exception(
        _errorMessage(e.response?.data, e.message ?? 'No se pudieron cargar novedades'),
      );
    }
  }

  Future<LogisticsTicket?> uploadEvidence(DeliveryConfirmation confirmation) async {
    if (confirmation.ticketId.isEmpty) return null;
    try {
      final map = <String, dynamic>{
        if (confirmation.type == 'novelty') ...{
          'novelty_reason_id': confirmation.noveltyReasonId,
          'description': confirmation.description,
        } else ...{
          'received_by_name': confirmation.receiverName,
          'received_by_identification': confirmation.receiverIdentification,
          'observation': confirmation.observation,
        },
        'latitude': confirmation.latitude,
        'longitude': confirmation.longitude,
        'accuracy': confirmation.accuracy,
        'occurred_at': _nowUtcIso(),
      }..removeWhere((_, value) => value == null || value == '');

      final files = [
        ...confirmation.photos,
        if (confirmation.photo != null) confirmation.photo!,
      ];
      final existingFiles = <MultipartFile>[];
      for (final file in files) {
        if (!await file.exists()) continue;
        final name = file.path.replaceAll(r'\', '/').split('/').last;
        existingFiles.add(await MultipartFile.fromFile(file.path, filename: name));
      }
      if (existingFiles.length == 1) {
        map['photo'] = existingFiles.first;
      } else if (existingFiles.length > 1) {
        map['photos[]'] = existingFiles;
      }

      final endpoint = confirmation.type == 'novelty'
          ? LogisticsApiPaths.novelties(confirmation.ticketId)
          : LogisticsApiPaths.evidence(confirmation.ticketId);
      final res = await _dio.post(
        endpoint,
        data: FormData.fromMap(map),
        options: Options(contentType: Headers.multipartFormDataContentType),
      );
      final code = res.statusCode ?? 0;
      if (code < 200 || code >= 300) {
        throw Exception(_errorMessage(res.data, 'No se pudo guardar la evidencia'));
      }
      return await getTicketById(confirmation.ticketId);
    } on DioException catch (e) {
      throw Exception(
        _errorMessage(e.response?.data, e.message ?? 'No se pudo guardar la evidencia'),
      );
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
      if (payload is Map) {
        final payloadMap = Map<String, dynamic>.from(payload);
        final nestedTicket = payloadMap['ticket'];
        if (nestedTicket is Map) return Map<String, dynamic>.from(nestedTicket);
        return payloadMap;
      }
      return map;
    }
    return null;
  }

  bool _hasMoreData(dynamic data, int page, List<LogisticsTicket> tickets) {
    if (data is! Map) return tickets.length >= 20;
    final map = Map<String, dynamic>.from(data);
    final meta = map['meta'];
    if (meta is Map) {
      final metaMap = Map<String, dynamic>.from(meta);
      final current = _toInt(metaMap['current_page'] ?? metaMap['page']) ?? page;
      final last = _toInt(metaMap['last_page']);
      if (last != null) return current < last;
      final total = _toInt(metaMap['total']);
      final perPage = _toInt(metaMap['per_page']);
      if (total != null && perPage != null) return current * perPage < total;
    }
    final links = map['links'];
    if (links is Map) {
      return links['next'] != null;
    }
    return tickets.length >= 20;
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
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

class LogisticsTicketsPage {
  const LogisticsTicketsPage({
    required this.tickets,
    required this.hasMoreData,
  });

  final List<LogisticsTicket> tickets;
  final bool hasMoreData;
}
