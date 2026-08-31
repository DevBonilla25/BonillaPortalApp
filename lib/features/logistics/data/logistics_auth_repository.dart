import 'package:dio/dio.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';

/// Resultado de autenticación contra el backend logístico (Laravel Sanctum).
class LogisticsAuthResult {
  const LogisticsAuthResult._({
    required this.success,
    this.user,
    this.token,
    this.errorMessage = '',
  });

  const LogisticsAuthResult.ok(User user, String token)
      : this._(success: true, user: user, token: token);

  const LogisticsAuthResult.fail(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final User? user;
  final String? token;
  final String errorMessage;
}

class LogisticsAuthRepository {
  LogisticsAuthRepository({required Dio dio, SharedPref? prefs})
      : _dio = dio,
        _prefs = prefs ?? SharedPref();

  final Dio _dio;
  final SharedPref _prefs;

  static const _tokenKey = SharedPref.logisticsTokenKey;
  static const _userKey = SharedPref.logisticsUserKey;

  // ── Login ──────────────────────────────────────────────────────────────

  Future<LogisticsAuthResult> login(String email, String password) async {
    try {
      final res = await _dio.post(
        LogisticsApiPaths.authLogin,
        data: {
          'email': email,
          'password': password,
          'device_name': 'flutter-app',
        },
      );

      final code = res.statusCode ?? 0;
      final body = _toMap(res.data);

      if (code >= 200 && code < 300 && body != null) {
        final token = _extractToken(body);
        final userData = _extractUser(body);

        if (token == null || token.isEmpty) {
          return const LogisticsAuthResult.fail(
              'El servidor no devolvió un token de acceso');
        }

        _prefs.save(_tokenKey, token);

        final user = User.fromJson(userData);
        await _saveUser(user);

        return LogisticsAuthResult.ok(user, token);
      }

      final msg = body?['message'] ?? body?['error'] ?? 'Credenciales inválidas';
      return LogisticsAuthResult.fail(msg.toString());
    } on DioException catch (e) {
      final body = _toMap(e.response?.data);
      final msg = body?['message'] ?? e.message ?? 'Error de conexión';
      return LogisticsAuthResult.fail(msg.toString());
    } catch (e) {
      return LogisticsAuthResult.fail(e.toString());
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      final token = await readToken();
      if (token != null) {
        _dio.post(
          LogisticsApiPaths.authLogout,
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
      }
    } catch (_) {}
    await _clearLocalSession();
  }

  Future<void> _clearLocalSession() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    await _prefs.remove(SharedPref.logisticsSyncedFcmTokenKey);
  }

  // ── Me ─────────────────────────────────────────────────────────────────

  Future<User?> me() async {
    final token = await readToken();
    if (token == null || token.isEmpty) return null;

    try {
      final res = await _dio.get(
        LogisticsApiPaths.authMe,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final code = res.statusCode ?? 0;
      if (code == 401) {
        await _clearLocalSession();
        return null;
      }
      if (code < 200 || code >= 300) return null;

      final body = _toMap(res.data);
      if (body == null) return null;

      final userData = _extractUser(body);
      final user = User.fromJson(userData);
      await _saveUser(user);
      return user;
    } on DioException {
      return null;
    }
  }

  // ── Token helpers ──────────────────────────────────────────────────────

  Future<String?> readToken() async {
    final raw = await _prefs.read(_tokenKey);
    if (raw is String && raw.isNotEmpty) return raw;
    return null;
  }

  // ── Parsing helpers ────────────────────────────────────────────────────

  /// Sanctum puede devolver el token directamente como string o dentro de un
  /// campo `token` / `access_token` / `plainTextToken`.
  String? _extractToken(Map<String, dynamic> body) {
    return (body['token'] ?? body['access_token'] ?? body['plainTextToken'])
        ?.toString();
  }

  /// Mapea JSON de Laravel al modelo [User] de la app.
  Map<String, dynamic> _extractUser(Map<String, dynamic> body) {
    final nested = body['user'] ?? body['data'];
    final raw = nested is Map ? Map<String, dynamic>.from(nested) : body;

    final fullName = (raw['name'] ?? '').toString();
    final parts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
    final nombres = parts.isNotEmpty ? parts.first : '';
    final apellidos = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    final roles = raw['roles'] ?? raw['role_names'];
    final rolesList = roles is List
        ? roles.map((role) {
            if (role is Map) {
              return (role['name'] ?? role['slug'] ?? '').toString();
            }
            return role.toString();
          }).where((role) => role.isNotEmpty).toList()
        : <String>[];
    final rol = rolesList.isNotEmpty ? rolesList.join(', ') : '';

    return {
      'id': raw['id'],
      'nombres': nombres,
      'apellidos': apellidos,
      'fullName': fullName,
      'email': raw['email'],
      'telefono': raw['phone'],
      'activo': raw['is_active'],
      'rol': rol,
      'rolesList': rolesList,
      'userName': raw['email'],
    };
  }

  Future<void> _saveUser(User user) async {
    _prefs.save(_userKey, user.toJson());
  }

  Future<User?> readCachedUser() async {
    final raw = await _prefs.read(_userKey);
    if (raw is Map<String, dynamic>) return User.fromJson(raw);
    if (raw is Map) return User.fromJson(Map<String, dynamic>.from(raw));
    return null;
  }

  /// Token Laravel + usuario en /me o caché; si no es válido, limpia sesión.
  Future<bool> hasValidSession() async {
    final token = await readToken();
    if (token == null || token.isEmpty) return false;

    final user = await me();
    if (user != null && (user.id ?? '').isNotEmpty) return true;

    final cached = await readCachedUser();
    if (cached != null && (cached.id ?? '').isNotEmpty) return true;

    await logout();
    return false;
  }

  Map<String, dynamic>? _toMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }
}
