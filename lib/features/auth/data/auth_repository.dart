import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';

/// Login contra el API y lectura/escritura mínima en preferencias.
class AuthRepository {
  AuthRepository({required Dio dio, SharedPref? sharedPref})
    : _dio = dio,
      _prefs = sharedPref ?? SharedPref();

  final Dio _dio;
  final SharedPref _prefs;

  static const _loginPath = '/api/ApiAccess/Login';
  static const _registerPath = '/api/ApiAccess/register';

  Future<Object> login(
    String email,
    String password,
    String firebaseToken,
  ) async {
    try {
      final res = await _dio.get(
        _loginPath,
        queryParameters: {
          'User': email,
          'Password': password,
          'firebaseToken': firebaseToken,
        },
      );
      final envelope = readResponse(res.data);
      final body = _toMap(envelope.data);
      if (body == null) {
        return ResponseApi(
          title: 'Error',
          detail: 'Respuesta inválida',
          status: res.statusCode,
        );
      }
      final code = res.statusCode ?? 0;
      if (code == 200 || code == 201) {
        return User.fromJson(body);
      }
      return ResponseApi.fromJson(body)..status = res.statusCode;
    } on DioException catch (e) {
      final body = _toMap(e.response?.data);
      if (body != null) {
        return ResponseApi.fromJson(body);
      }
      return ResponseApi(
        title: 'Error',
        detail: e.message ?? 'Sin conexión',
        status: e.response?.statusCode ?? 500,
      );
    } catch (e) {
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }

  Map<String, dynamic>? _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  Future<void> saveUser(User user) async {
    await _prefs.save('user', user.toJson());
  }

  Future<Map<String, dynamic>?> readUserJson() async {
    final raw = await _prefs.read('user');
    return _toMap(raw);
  }

  void saveFirebaseToken(String? token) {
    _prefs.save('firebaseToken', token);
  }

  /// Alta de usuario (mismo contrato que el antiguo `UsersProvider.create`).
  Future<ResponseApi> register({
    required String firstName,
    required String lastName,
    required String userName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      return ResponseApi(
        detail:
            'No tienes acceso a Internet. Conéctese a una red Wi-Fi o de datos móviles.',
        title: '',
      );
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        _registerPath,
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'userName': userName,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
        },
      );
      final body = _toMap(res.data);
      if (body == null) {
        return ResponseApi(
          title: 'Error',
          detail: 'Respuesta inválida',
          status: res.statusCode,
        );
      }
      return ResponseApi.fromJson(body);
    } on DioException catch (e) {
      final body = _toMap(e.response?.data);
      if (body != null) {
        return ResponseApi.fromJson(body);
      }
      return ResponseApi(
        title: 'Error',
        detail: e.message ?? 'Sin conexión',
        status: e.response?.statusCode ?? 500,
      );
    } catch (e) {
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }
}
