import 'dart:io';

import 'package:dio/dio.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';

/// Acceso HTTP a endpoints de transferencias (antes en [TransfersProvider] con `http`).
class TransfersRepository {
  TransfersRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static const _api = '/api/ApiAccess';

  List<Transfer> _listFrom(dynamic data) {
    if (data is! List) return [];
    return data
        .map((e) => Transfer.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Map<String, dynamic> _transferBody(Transfer transfer) {
    final map = Map<String, dynamic>.from(transfer.toJson());
    map.removeWhere((_, v) => v == null);
    return map;
  }

  String _toUtcIso(DateTime? value) {
    return (value ?? DateTime.now()).toUtc().toIso8601String();
  }

  String _nowUtcIso() {
    return DateTime.now().toUtc().toIso8601String();
  }

  Future<List<Transfer>> getTransfersByUser(
    String userId, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransfers',
        queryParameters: {
          'userId': userId,
          'page': page,
          'pageSize': pageSize,
        },
      );
      return _listFrom(res.data);
    } on DioException {
      return [];
    }
  }

  Future<List<Transfer>> getTransfersByUserAndName(
    String userId,
    String searchTerm,
  ) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransfers',
        queryParameters: {
          'userId': userId,
          'searchTerm': searchTerm,
        },
      );
      return _listFrom(res.data);
    } on DioException {
      return [];
    }
  }

  Future<List<Transfer>> getTransferByPallet(String palletId) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransferByPallet',
        queryParameters: {'Id': palletId},
      );
      return _listFrom(res.data);
    } on DioException {
      return [];
    }
  }

  Future<Transfer?> getTransferById(String id) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransferById',
        queryParameters: {'id': id},
      );
      final data = res.data;
      if (data is! Map) return null;
      return Transfer.fromJson(Map<String, dynamic>.from(data));
    } on DioException {
      return null;
    }
  }

  Future<bool> createTransfer(Transfer transfer) async {
    try {
      final res = await _dio.post(
        '$_api/AddTransfer',
        data: _transferBody(transfer),
      );
      if (res.statusCode != 201) return false;
      final data = res.data;
      if (data is String) return data.contains('Ok');
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> createTransferWithImage(Transfer transfer, File? imageFile) async {
    try {
      final map = <String, dynamic>{
        'codigoInterno': transfer.codigoInterno ?? '',
        'fechaEnvio': _toUtcIso(transfer.fechaEnvio),
        'idUserEnvia': transfer.idUserEnvia ?? '',
        'nombreUserEnvia': transfer.nombreUserEnvia ?? '',
        'idUserRecibe': transfer.idUserRecibe ?? '',
        'nombreUserRecibe': transfer.nombreUserRecibe ?? '',
        'estado': transfer.estado ?? '',
        'jsonPalets': transfer.jsonPalets ?? '',
      };
      if (imageFile != null && await imageFile.exists()) {
        final name = imageFile.path.replaceAll(r'\', '/').split('/').last;
        map['FotoFile'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: name,
        );
      }
      final formData = FormData.fromMap(map);
      final res = await _dio.post('$_api/AddTransfer', data: formData);
      return res.statusCode == 201;
    } on DioException {
      return false;
    }
  }

  Future<bool> createReclamo(Transfer transfer) async {
    try {
      final formData = FormData.fromMap({
        'codigoInterno': transfer.codigoInterno ?? '',
        'fechaEnvio': _toUtcIso(transfer.fechaEnvio),
        'idUserEnvia': transfer.idUserEnvia ?? '',
        'nombreUserEnvia': transfer.nombreUserEnvia ?? '',
        'estado': transfer.estado ?? '',
        'jsonPalets': transfer.jsonPalets ?? '',
      });
      final res = await _dio.post('$_api/AddReclamo', data: formData);
      return res.statusCode == 201;
    } on DioException {
      return false;
    }
  }

  Future<bool> processTransfer(
    String transferenciaId,
    String estado,
    String observaciones,
    String imageArray,
  ) async {
    try {
      final res = await _dio.post(
        '$_api/ProcessTransfer',
        data: {
          'TransferenciaId': transferenciaId,
          'Estado': estado,
          'Observaciones': observaciones,
          'ImageArray': imageArray,
          'FechaProceso': _nowUtcIso(),
        },
      );
      return res.statusCode == 201;
    } on DioException {
      return false;
    }
  }

  Future<bool> anularTransfer(String transferenciaId, String observaciones) async {
    try {
      final res = await _dio.post(
        '$_api/AnularTransfer',
        data: {
          'TransferenciaId': transferenciaId,
          'Observaciones': observaciones,
          'FechaAnulado': _nowUtcIso(),
        },
      );
      return res.statusCode == 201;
    } on DioException {
      return false;
    }
  }
}
