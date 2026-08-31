import 'dart:io';
import 'package:dio/dio.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_location.dart';

class DeliveryRoutesRepository {
  DeliveryRoutesRepository({required Dio dio}) : _dio = dio;
  final Dio _dio;
  Future<List<DeliveryRoute>> getRoutes() async {
    final response = await _request(
      () => _dio.get(LogisticsApiPaths.deliveryRoutes),
      'No se pudieron cargar las rutas.',
    );
    final list = _list(response.data);
    return list
        .whereType<Map>()
        .map((e) => DeliveryRoute.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<DeliveryRoute> getRoute(String id) async {
    final response = await _request(
      () => _dio.get(LogisticsApiPaths.deliveryRouteDetail(id)),
      'No se pudo cargar la ruta.',
    );
    final map = _map(response.data);
    if (map == null) throw Exception('La ruta no contiene datos validos.');
    return DeliveryRoute.fromJson(map);
  }

  Future<DeliveryRoute> startRoute({LogisticsLocation? location}) async {
    final response = await _request(
      () => _dio.post(
        LogisticsApiPaths.driverRouteStart,
        data: {
          if (location?.latitude != null) 'latitude': location!.latitude,
          if (location?.longitude != null) 'longitude': location!.longitude,
          if (location?.accuracy != null) 'accuracy': location!.accuracy,
          if (location != null) 'location_source': 'gps',
          'recorded_at': (location?.capturedAt ?? DateTime.now()).toUtc().toIso8601String(),
          'connection_status': 'online',
          'local_event_id': 'route-start-${DateTime.now().microsecondsSinceEpoch}',
        },
      ),
      'No se pudo iniciar la ruta.',
    );
    final map = _map(response.data);
    if (map == null) throw Exception('El inicio no devolvio una ruta valida.');
    return DeliveryRoute.fromJson(map);
  }
  Future<DeliveryRoute> registerEvent({
    required String routeId,
    required DeliveryRouteAction action,
    LogisticsLocation? location,
  }) async {
    final response = await _request(
      () => _dio.post(
        LogisticsApiPaths.deliveryRouteEvents(routeId),
        data: {
          'event': action.code,
          'type': action.code,
          if (location?.latitude != null) 'latitude': location!.latitude,
          if (location?.longitude != null) 'longitude': location!.longitude,
          if (location?.accuracy != null) 'accuracy': location!.accuracy,
          if (location != null) 'location_source': 'gps',
          'recorded_at': (location?.capturedAt ?? DateTime.now())
              .toUtc()
              .toIso8601String(),
          'connection_status': 'online',
          'local_event_id':
              'route-$routeId-${DateTime.now().microsecondsSinceEpoch}',
        },
      ),
      action == DeliveryRouteAction.complete
          ? 'No se pudo cerrar la ruta. Verifica que no existan tickets pendientes.'
          : 'No se pudo registrar el evento.',
    );
    final map = _map(response.data);
    return map == null ? getRoute(routeId) : DeliveryRoute.fromJson(map);
  }

  Future<DeliveryRoute> reportNovelty({
    required String routeId,
    required String reasonId,
    required String description,
    LogisticsLocation? location,
    List<File> photos = const [],
  }) async {
    final data = <String, dynamic>{
      'novelty_reason_id': reasonId,
      'description': description,
      if (location?.latitude != null) 'latitude': location!.latitude,
      if (location?.longitude != null) 'longitude': location!.longitude,
      if (location?.accuracy != null) 'accuracy': location!.accuracy,
      if (location != null) 'location_source': 'gps',
      'recorded_at': (location?.capturedAt ?? DateTime.now())
          .toUtc()
          .toIso8601String(),
    };
    final uploads = <MultipartFile>[];
    for (final photo in photos.take(10)) {
      if (await photo.exists())
        uploads.add(
          await MultipartFile.fromFile(
            photo.path,
            filename: photo.uri.pathSegments.last,
          ),
        );
    }
    if (uploads.isNotEmpty) data['photos[]'] = uploads;
    final response = await _request(
      () => _dio.post(
        LogisticsApiPaths.deliveryRouteNovelties(routeId),
        data: FormData.fromMap(data),
        options: Options(contentType: Headers.multipartFormDataContentType),
      ),
      'No se pudo reportar la novedad.',
    );
    final map = _map(response.data);
    return map == null ? getRoute(routeId) : DeliveryRoute.fromJson(map);
  }

  Future<Response<dynamic>> _request(
    Future<Response<dynamic>> Function() send,
    String fallback,
  ) async {
    try {
      final response = await send();
      final code = response.statusCode ?? 0;
      if (code < 200 || code >= 300)
        throw Exception(_message(response.data, fallback));
      return response;
    } on DioException catch (e) {
      throw Exception(
        _message(
          e.response?.data,
          e.type == DioExceptionType.connectionError
              ? 'Sin conexion. Revisa tu señal e intenta nuevamente.'
              : fallback,
        ),
      );
    }
  }

  String _message(dynamic data, String fallback) {
    if (data is Map) {
      final value = data['message'] ?? data['error'] ?? data['detail'];
      if (value != null && value.toString().isNotEmpty) return value.toString();
      final errors = data['errors'];
      if (errors is Map && errors.values.isNotEmpty)
        return errors.values.first.toString().replaceAll(
          RegExp(r'^\[|\]$'),
          '',
        );
    }
    return fallback;
  }

  List<dynamic> _list(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final payload = data['data'] ?? data['routes'] ?? data['items'];
      if (payload is List) return payload;
    }
    return const [];
  }

  Map<String, dynamic>? _map(dynamic data) {
    if (data is! Map) return null;
    final root = Map<String, dynamic>.from(data);
    final payload = root['data'] ?? root['route'];
    if (payload is Map) {
      final map = Map<String, dynamic>.from(payload);
      final route = map['route'];
      return route is Map ? Map<String, dynamic>.from(route) : map;
    }
    return root;
  }
}



