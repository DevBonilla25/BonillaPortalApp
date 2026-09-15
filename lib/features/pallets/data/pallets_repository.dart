import 'package:dio/dio.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';

/// Acceso HTTP a endpoints de pallets (antes en [PalletsProvider] con `http`).
class PalletsRepository {
  PalletsRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static const _api = '/api/ApiAccess';

  List<Pallet> _listFrom(dynamic data) {
    if (data is! List) return [];
    return data
        .map((e) => Pallet.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<Pallet>> getPaletsByUser(
    String userId, {
    String searchTerm = '',
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final res = await _dio.get(
        '$_api/GetPaletsByUser',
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

  Future<List<Pallet>> getAllPalets({
    String searchTerm = '',
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final res = await _dio.get(
        '$_api/GetAllPalets',
        queryParameters: {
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

  Future<List<Pallet>> listProductsRecentAdd() async {
    try {
      final res = await _dio.get('$_api/listProductsRecentAdd');
      return _listFrom(readResponse(res.data).data);
    } on DioException {
      return [];
    }
  }

  Future<List<Pallet>> listProductsRandom() async {
    try {
      final res = await _dio.get('$_api/listProductsRandom');
      return _listFrom(readResponse(res.data).data);
    } on DioException {
      return [];
    }
  }

  Future<List<Pallet>> getBySubcategory(String idSubcategory) async {
    try {
      final res = await _dio.get('$_api/findBySubcategory/$idSubcategory');
      return _listFrom(readResponse(res.data).data);
    } on DioException {
      return [];
    }
  }

  Future<List<Pallet>> getByCategory(String idCategory) async {
    try {
      final res = await _dio.get('$_api/findByCategory/$idCategory');
      return _listFrom(readResponse(res.data).data);
    } on DioException {
      return [];
    }
  }

  Future<List<Pallet>> getByCategoryAndProductName(
    String idCategory,
    String productName,
  ) async {
    try {
      final res = await _dio.get(
        '$_api/findByCategoryAndProductName/$idCategory/$productName',
      );
      return _listFrom(readResponse(res.data).data);
    } on DioException {
      return [];
    }
  }
}
