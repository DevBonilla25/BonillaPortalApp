import 'dart:io';

import 'package:dio/dio.dart';

import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_location.dart';
import 'package:bonilla_portal/features/logistics/domain/pickup_order.dart';

class PickupOrdersRepository {
  PickupOrdersRepository({required Dio dio}) : _dio = dio;
  final Dio _dio;

  Future<List<PickupOrder>> getOrders() async {
    final response = await _dio.get(LogisticsApiPaths.pickupOrders);
    _ensureSuccess(response, 'No se pudieron cargar los retiros.');
    return _list(response.data)
        .whereType<Map>()
        .map((item) => PickupOrder.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<PickupOrder> getOrder(String id) async {
    final response = await _dio.get(LogisticsApiPaths.pickupOrderDetail(id));
    _ensureSuccess(response, 'No se pudo cargar el retiro.');
    final map = _map(response.data);
    if (map == null) throw Exception('El retiro no contiene datos validos.');
    return PickupOrder.fromJson(map);
  }

  Future<PickupOrder> registerEvent({
    required String pickupId,
    required String action,
    String notes = '',
    List<File> photos = const [],
    LogisticsLocation? location,
  }) async {
    final data = <String, dynamic>{
      'action': action,
      if (notes.trim().isNotEmpty) 'notes': notes.trim(),
      if (location?.latitude != null) 'latitude': location!.latitude,
      if (location?.longitude != null) 'longitude': location!.longitude,
      if (location?.accuracy != null) 'accuracy': location!.accuracy,
      if (location != null) 'location_source': 'gps',
      'occurred_at': (location?.capturedAt ?? DateTime.now())
          .toUtc()
          .toIso8601String(),
      'local_event_id':
          'pickup-$pickupId-${DateTime.now().microsecondsSinceEpoch}',
    };
    final uploads = <MultipartFile>[];
    for (final photo in photos.take(10)) {
      if (await photo.exists()) {
        uploads.add(await MultipartFile.fromFile(
          photo.path,
          filename: photo.uri.pathSegments.last,
        ));
      }
    }
    if (uploads.isNotEmpty) data['photos[]'] = uploads;
    final response = await _dio.post(
      LogisticsApiPaths.pickupOrderEvents(pickupId),
      data: FormData.fromMap(data),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    _ensureSuccess(response, 'No se pudo actualizar el retiro.');
    final map = _map(response.data);
    return map == null ? getOrder(pickupId) : PickupOrder.fromJson(map);
  }

  void _ensureSuccess(Response<dynamic> response, String fallback) {
    final code = response.statusCode ?? 0;
    if (code >= 200 && code < 300) return;
    final data = response.data;
    final message = data is Map
        ? data['message'] ?? data['error'] ?? data['detail']
        : null;
    throw Exception(message?.toString() ?? fallback);
  }

  List<dynamic> _list(dynamic data) {
    if (data is List) return data;
    if (data is! Map) return const [];
    final root = Map<String, dynamic>.from(data);
    final payload = root['data'] ?? root['pickup_orders'] ?? root['items'];
    if (payload is List) return payload;
    if (payload is Map) {
      final nested = payload['data'] ??
          payload['pickup_orders'] ??
          payload['items'];
      if (nested is List) return nested;
    }
    return const [];
  }

  Map<String, dynamic>? _map(dynamic data) {
    if (data is! Map) return null;
    var current = Map<String, dynamic>.from(data);
    for (var level = 0; level < 3; level++) {
      final nested = current['data'] ??
          current['pickup_order'] ??
          current['pickup'];
      if (nested is! Map) break;
      current = Map<String, dynamic>.from(nested);
    }
    return current;
  }
}
