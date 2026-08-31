import 'package:dio/dio.dart';

import 'package:bonilla_portal/features/supply/domain/supply_operation.dart';

class SupplyRepository {
  SupplyRepository({required Dio dio}) : _dio = dio;
  final Dio _dio;

  static const operationsPath = '/api/v1/logistic-operations';

  Future<List<SupplyOperation>> getOperations() async {
    final response = await _dio.get(operationsPath);
    _ensureSuccess(response, 'No se pudieron cargar los abastecimientos');
    return _payloadList(response.data)
        .map(SupplyOperation.fromJson)
        .where((operation) => operation.id.isNotEmpty)
        .toList();
  }

  Future<SupplyOperation> getOperation(String id) async {
    final response = await _dio.get('$operationsPath/$id');
    _ensureSuccess(response, 'No se pudo cargar la operación');
    final data = _payloadMap(response.data);
    if (data == null) throw const SupplyApiException('Respuesta inválida del servidor');
    return SupplyOperation.fromJson(data);
  }

  Future<SupplyOperation> transition(String id, String action) async {
    final response = await _dio.post(
      '$operationsPath/$id/transition',
      data: {'action': action},
    );
    _ensureSuccess(response, 'No se pudo cambiar el estado');
    final data = _payloadMap(response.data);
    return data == null ? getOperation(id) : SupplyOperation.fromJson(data);
  }

  Future<SupplyOperation> uploadPlantExitDocument(
    String id,
    String filePath, {
    ProgressCallback? onSendProgress,
  }) async {
    final fileName = filePath.replaceAll(r'\', '/').split('/').last;
    final response = await _dio.post(
      '$operationsPath/$id/attachments',
      data: FormData.fromMap({
        'collection': 'plant_exit_document',
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      }),
      options: Options(contentType: Headers.multipartFormDataContentType),
      onSendProgress: onSendProgress,
    );
    _ensureSuccess(response, 'No se pudo cargar la guía');
    return getOperation(id);
  }

  Future<SupplyOperation> reportIncident(
    String id, {
    required String description,
    String? filePath,
  }) async {
    final data = <String, dynamic>{'description': description};
    if (filePath != null && filePath.isNotEmpty) {
      final fileName = filePath.replaceAll(r'\', '/').split('/').last;
      data['file'] =
          await MultipartFile.fromFile(filePath, filename: fileName);
    }
    final response = await _dio.post(
      '$operationsPath/$id/incidents',
      data: FormData.fromMap(data),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    _ensureSuccess(response, 'No se pudo reportar el incidente');
    return getOperation(id);
  }

  void _ensureSuccess(Response response, String fallback) {
    final code = response.statusCode ?? 0;
    if (code >= 200 && code < 300) return;
    final data = response.data;
    var message = fallback;
    if (data is Map) {
      message = (data['message'] ?? data['detail'] ?? data['error'] ?? fallback).toString();
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
      }
    }
    throw SupplyApiException(message, statusCode: code);
  }

  List<Map<String, dynamic>> _payloadList(dynamic body) {
    if (body is List) return _maps(body);
    if (body is Map) {
      final value = body['data'] ?? body['operations'] ?? body['items'];
      if (value is List) return _maps(value);
      if (value is Map && value['data'] is List) return _maps(value['data']);
    }
    return const [];
  }

  Map<String, dynamic>? _payloadMap(dynamic body) {
    if (body is! Map) return null;
    final map = Map<String, dynamic>.from(body);
    final value = map['data'] ?? map['operation'];
    if (value is Map) {
      final nested = value['operation'];
      return Map<String, dynamic>.from(nested is Map ? nested : value);
    }
    return map;
  }

  List<Map<String, dynamic>> _maps(List value) => value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

class SupplyApiException implements Exception {
  const SupplyApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}
