import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';
import 'package:bonilla_portal/core/domain/user.dart';

/// Resultado del login contra el portal ASP.NET (pallets).
class PortalLoginAttempt {
  const PortalLoginAttempt._({
    this.user,
    this.errorMessage = '',
  });

  const PortalLoginAttempt.success(User user) : this._(user: user);

  const PortalLoginAttempt.fail(String message)
      : this._(errorMessage: message);

  final User? user;
  final String errorMessage;

  bool get isSuccess => user != null;
}

/// Login y registro contra el API portal ASP.NET (sin persistencia local).
class AuthRepository {
  AuthRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static const _loginPath = '/api/ApiAccess/Login';
  static const _registerPath = '/api/ApiAccess/register';

  Future<Object> login(String email, String password, String firebaseToken) async {
    final attempt = await tryLoginPortal(email, password, firebaseToken);
    if (attempt.isSuccess && attempt.user != null) {
      return attempt.user!;
    }
    if (attempt.errorMessage.isNotEmpty) {
      return ResponseApi(title: 'Error', detail: attempt.errorMessage, status: 401);
    }
    return ResponseApi(title: 'Error', detail: 'Error de autenticación', status: 401);
  }

  /// Login ASP.NET (usuario o correo + contraseña). [firebaseToken] puede ir vacío.
  Future<PortalLoginAttempt> tryLoginPortal(
    String userOrEmail,
    String password,
    String firebaseToken,
  ) async {
    try {
      final res = await _dio.get(
        _loginPath,
        queryParameters: {
          'User': userOrEmail,
          'Password': password,
          'firebaseToken': firebaseToken,
        },
      );
      final body = _toMap(res.data);
      if (body == null) {
        return const PortalLoginAttempt.fail('Respuesta inválida');
      }
      final code = res.statusCode ?? 0;
      if (code == 200 || code == 201) {
        return PortalLoginAttempt.success(User.fromJson(body));
      }
      try {
        return PortalLoginAttempt.fail(
          ResponseApi.fromJson(body).detail ?? 'Credenciales inválidas',
        );
      } catch (_) {
        return const PortalLoginAttempt.fail('Credenciales inválidas');
      }
    } on DioException catch (e) {
      final body = _toMap(e.response?.data);
      if (body != null) {
        try {
          return PortalLoginAttempt.fail(
            ResponseApi.fromJson(body).detail ?? e.message ?? 'Sin conexión',
          );
        } catch (_) {}
      }
      return PortalLoginAttempt.fail(e.message ?? 'Sin conexión');
    } catch (e) {
      return PortalLoginAttempt.fail(e.toString());
    }
  }

  Map<String, dynamic>? _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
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
