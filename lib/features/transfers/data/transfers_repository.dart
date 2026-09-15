import 'dart:io';

import 'package:dio/dio.dart';
import 'package:bonilla_portal/features/transfers/domain/transfer.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';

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

  Future<List<Transfer>> getTransfersByUser(
    String userId, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransfers',
        queryParameters: {'userId': userId, 'page': page, 'pageSize': pageSize},
      );
      return _listFrom(readResponse(res.data).data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<List<Transfer>> getTransfersByUserAndName(
    String userId,
    String searchTerm, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransfers',
        queryParameters: {
          'userId': userId,
          'searchTerm': searchTerm,
          'page': page,
          'pageSize': pageSize,
        },
      );
      return _listFrom(readResponse(res.data).data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<List<Transfer>> getTransferByPallet(String palletId) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransferByPallet',
        queryParameters: {'Id': palletId},
      );
      return _listFrom(readResponse(res.data).data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<Transfer?> getTransferById(String id) async {
    try {
      final res = await _dio.get(
        '$_api/GetTransferById',
        queryParameters: {'id': id},
      );
      final data = readResponse(res.data).data;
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
      readResponse(res.data);
      return true;
    } on DioException {
      return false;
    }
  }

  Future<ResponseApi<dynamic>> createTransferWithImage(
    Transfer transfer,
    File? imageFile,
  ) async {
    try {
      final map = <String, dynamic>{
        'codigoInterno': transfer.codigoInterno ?? '',
        'fechaEnvio': transfer.fechaEnvio?.toIso8601String() ?? '',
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
      return readResponse(res.data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<ResponseApi<dynamic>> createReclamo(Transfer transfer) async {
    try {
      final formData = FormData.fromMap({
        'codigoInterno': transfer.codigoInterno ?? '',
        'fechaEnvio': transfer.fechaEnvio?.toIso8601String() ?? '',
        'idUserEnvia': transfer.idUserEnvia ?? '',
        'nombreUserEnvia': transfer.nombreUserEnvia ?? '',
        'estado': transfer.estado ?? '',
        'jsonPalets': transfer.jsonPalets ?? '',
      });
      final res = await _dio.post('$_api/AddReclamo', data: formData);
      return readResponse(res.data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<ResponseApi<dynamic>> processTransfer(
    String transferenciaId,
    String idUserProcesa,
    String estado,
    String observaciones,
  ) async {
    try {
      final res = await _dio.post(
        '$_api/ProcessTransfer',
        data: {
          'transferenciaId': transferenciaId,
          'idUserProcesa': idUserProcesa,
          'estado': estado,
          'observaciones': observaciones,
        },
      );
      return readResponse(res.data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<ResponseApi<dynamic>> anularTransfer(
    String transferenciaId,
    String idUserProcesa,
    String observaciones,
  ) async {
    try {
      final res = await _dio.post(
        '$_api/AnularTransfer',
        data: {
          'transferenciaId': transferenciaId,
          'idUserProcesa': idUserProcesa,
          'observaciones': observaciones,
        },
      );
      return readResponse(res.data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }
}
