import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/vehicle_maintenance_order.dart';
import 'logistics_api_paths.dart';
import 'maintenance_order_photo.dart';

typedef MaintenanceOrderJson = Map<String, dynamic>;

class VehicleMaintenanceOrderError implements Exception {
  const VehicleMaintenanceOrderError(this.status, this.body);

  final int? status;
  final MaintenanceOrderJson body;

  String? get code =>
      (body['code'] ?? body['error_code'] ?? body['error'])?.toString();

  String get message =>
      (body['message'] ??
              (status == 403
                  ? 'No tienes permiso para generar órdenes de mantenimiento.'
                  : 'No se pudo procesar la orden de mantenimiento.'))
          .toString();

  Map<String, String> get fields {
    final errors = body['errors'];
    if (status != 422 || errors is! Map) return {};
    return errors.map(
      (key, value) => MapEntry(
        key.toString().split('.').first,
        value is List ? value.join(' ') : value.toString(),
      ),
    );
  }
}

class VehicleMaintenanceOrderRepository {
  VehicleMaintenanceOrderRepository(this._dio);

  final Dio _dio;
  static const path = LogisticsApiPaths.maintenanceOrders;

  Future<({List<VehicleMaintenanceOrder> orders, int? nextBeforeId})> list({
    int? beforeId,
  }) async {
    final body = _check(
      await _dio.get<dynamic>(
        path,
        queryParameters: beforeId == null ? null : {'before_id': beforeId},
      ),
    );
    return (
      orders: (body['orders'] as List)
          .map(
            (order) => VehicleMaintenanceOrder.fromJson(
              MaintenanceOrderJson.from(order as Map),
            ),
          )
          .toList(),
      nextBeforeId: body['next_before_id'] as int?,
    );
  }

  Future<MaintenanceOrderJson> options() async {
    final response = await _dio.get<dynamic>('$path/options');
    final body = _check(response);
    if (body['vehicle'] is! Map || body['vehicle']['id'] is! int) {
      throw VehicleMaintenanceOrderError(response.statusCode, {
        'message': body['message'] ?? 'No hay una unidad asignada.',
      });
    }
    return body;
  }

  Future<String> submit(MaintenanceOrderJson draft) async {
    final form = FormData();
    form.fields.addAll([
      MapEntry('vehicle_id', draft['vehicle']['id'].toString()),
      MapEntry('report_uuid', draft['uuid'] as String),
      MapEntry('description', draft['description'] as String),
      MapEntry('odometer', draft['odometer'] as String),
    ]);
    final systems = draft['systems'] as List;
    for (var i = 0; i < systems.length; i++) {
      form.fields.add(MapEntry('system_ids[$i]', systems[i].toString()));
    }
    final photos = (draft['photos'] as List).cast<String>();
    for (var i = 0; i < photos.length; i++) {
      final mime = photos[i].endsWith('.png') ? 'png' : 'jpeg';
      form.files.add(
        MapEntry(
          'photos[$i]',
          await MultipartFile.fromFile(
            photos[i],
            contentType: DioMediaType('image', mime),
          ),
        ),
      );
    }
    final body = _check(
      await _dio.post<dynamic>(
        path,
        data: form,
        options: Options(contentType: Headers.multipartFormDataContentType),
      ),
    );
    final folio = body['folio'];
    if (folio is! String || folio.trim().isEmpty) {
      throw const FormatException('El servidor no devolvió el folio.');
    }
    return folio;
  }

  MaintenanceOrderJson _check(Response<dynamic> response) {
    final data = response.data;
    final body = data is Map
        ? MaintenanceOrderJson.from(data)
        : <String, dynamic>{};
    if (response.statusCode != 200) {
      throw VehicleMaintenanceOrderError(response.statusCode, body);
    }
    return body;
  }
}

class VehicleMaintenanceOrderDraftStore {
  // Conserva la clave anterior para recuperar los borradores pendientes.
  VehicleMaintenanceOrderDraftStore(String userId)
    : _key = 'vehicle_failure_draft_$userId';

  final String _key;

  Future<MaintenanceOrderJson?> read() async {
    final value = (await SharedPreferences.getInstance()).getString(_key);
    return value == null
        ? null
        : MaintenanceOrderJson.from(jsonDecode(value) as Map);
  }

  Future<void> save(MaintenanceOrderJson draft) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, jsonEncode(draft))) {
      throw const FileSystemException('No se pudo guardar el borrador.');
    }
  }

  Future<void> remove() async {
    if (!await (await SharedPreferences.getInstance()).remove(_key)) {
      throw const FileSystemException('No se pudo borrar el borrador.');
    }
  }

  Future<String> copyPhoto(XFile photo) async {
    final prepared = await compute(
      prepareMaintenancePhoto,
      await photo.readAsBytes(),
    );
    if (prepared == null) {
      throw const FormatException(
        'No se pudo leer esta imagen. Prueba con otra foto o guárdala como JPEG o PNG.',
      );
    }
    final root = await getApplicationSupportDirectory();
    final directory = await Directory(
      '${root.path}/vehicle_maintenance_order_photos',
    ).create(recursive: true);
    final file = File(
      '${directory.path}/${const Uuid().v4()}.${prepared.extension}',
    );
    await file.writeAsBytes(prepared.bytes, flush: true);
    return file.path;
  }

  Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
