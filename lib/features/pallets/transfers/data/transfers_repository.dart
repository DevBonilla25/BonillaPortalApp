import 'dart:io';

import 'package:bonilla_portal/core/domain/response_api.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:dio/dio.dart';

class TransfersRepository {
  TransfersRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;
  static const _api = '/api/ApiAccess';

  List<Transfer> _listFrom(dynamic data) {
    if (data is! List) return [];
    return data
        .map(
          (item) => Transfer.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<List<Transfer>> getTransfersByUser(
    String userId, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final response = await _dio.get(
        '$_api/GetTransfers',
        queryParameters: {'userId': userId, 'page': page, 'pageSize': pageSize},
      );
      return _listFrom(readResponse(response.data).data);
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
      final response = await _dio.get(
        '$_api/GetTransfers',
        queryParameters: {
          'userId': userId,
          'searchTerm': searchTerm,
          'page': page,
          'pageSize': pageSize,
        },
      );
      return _listFrom(readResponse(response.data).data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<List<Transfer>> getTransferByPallet(String palletId) async {
    try {
      final response = await _dio.get(
        '$_api/GetTransferByPallet',
        queryParameters: {'Id': palletId},
      );
      return _listFrom(readResponse(response.data).data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<Transfer?> getTransferById(String id) async {
    try {
      final response = await _dio.get(
        '$_api/GetTransferById',
        queryParameters: {'id': id},
      );
      final data = readResponse(response.data).data;
      if (data is! Map) return null;
      return Transfer.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<ResponseApi<dynamic>> createTransferWithImage(
    Transfer transfer,
    File? imageFile,
  ) async {
    try {
      final body = <String, dynamic>{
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
        body['FotoFile'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: name,
        );
      }
      final response = await _dio.post(
        '$_api/AddTransfer',
        data: FormData.fromMap(body),
      );
      return readResponse(response.data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }

  Future<ResponseApi<dynamic>> createReclamo(Transfer transfer) async {
    try {
      final response = await _dio.post(
        '$_api/AddReclamo',
        data: FormData.fromMap({
          'codigoInterno': transfer.codigoInterno ?? '',
          'fechaEnvio': transfer.fechaEnvio?.toIso8601String() ?? '',
          'idUserEnvia': transfer.idUserEnvia ?? '',
          'nombreUserEnvia': transfer.nombreUserEnvia ?? '',
          'estado': transfer.estado ?? '',
          'jsonPalets': transfer.jsonPalets ?? '',
        }),
      );
      return readResponse(response.data);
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
      final response = await _dio.post(
        '$_api/ProcessTransfer',
        data: {
          'transferenciaId': transferenciaId,
          'idUserProcesa': idUserProcesa,
          'estado': estado,
          'observaciones': observaciones,
        },
      );
      return readResponse(response.data);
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
      final response = await _dio.post(
        '$_api/AnularTransfer',
        data: {
          'transferenciaId': transferenciaId,
          'idUserProcesa': idUserProcesa,
          'observaciones': observaciones,
        },
      );
      return readResponse(response.data);
    } on DioException catch (error) {
      throw apiExceptionFromDio(error);
    }
  }
}
