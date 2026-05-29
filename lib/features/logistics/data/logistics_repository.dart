import 'package:dio/dio.dart';

import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_mock_data.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_event.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class LogisticsRepository {
  LogisticsRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<LogisticsTicket>> getAssignedTickets({
    required String userId,
    required String role,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final res = await _dio.get(
        LogisticsApiPaths.tickets,
        queryParameters: {
          'userId': userId,
          'role': role,
          'page': page,
          'pageSize': pageSize,
        },
      );
      final tickets = _ticketListFrom(res.data);
      if (tickets.isEmpty && (res.statusCode ?? 0) >= 400) {
        return LogisticsMockData.tickets;
      }
      return tickets;
    } on DioException {
      return LogisticsMockData.tickets;
    }
  }

  Future<LogisticsTicket?> getTicketById(String ticketId) async {
    if (ticketId.isEmpty) return null;
    try {
      final res = await _dio.get(LogisticsApiPaths.ticketDetail(ticketId));
      final data = _payloadMap(res.data);
      if (data == null || (res.statusCode ?? 0) >= 400) {
        return LogisticsMockData.findById(ticketId);
      }
      return LogisticsTicket.fromJson(data);
    } on DioException {
      return LogisticsMockData.findById(ticketId);
    }
  }

  /*
  Future<bool> registerEvent(LogisticsEvent event) async {
    final ticketId = event.ticketId ?? '';
    if (ticketId.isEmpty) return false;
    try {
      final res = await _dio.post(
        LogisticsApiPaths.ticketEvents(ticketId),
        data: event.toJson()..removeWhere((_, value) => value == null),
      );
      final code = res.statusCode ?? 0;
      return code >= 200 && code < 300;
    } on DioException {
      return false;
    }
  }

   */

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
}
