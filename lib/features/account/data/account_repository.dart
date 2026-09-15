import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:bonilla_portal/features/auth/data/auth_repository.dart';
import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/network/api_helper.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';

/// Perfil de usuario: lectura desde caché, detalle remoto y actualización multipart.
class AccountRepository {
  AccountRepository({required AuthRepository authRepository})
    : _auth = authRepository;

  final AuthRepository _auth;

  static const _base = Environment.apiBonillaPortal;
  static const _apiPrefix = '/api/ApiAccess';

  static String _fileName(String path) {
    final normalized = path.replaceAll(r'\', '/');
    final i = normalized.lastIndexOf('/');
    return i == -1 ? normalized : normalized.substring(i + 1);
  }

  Future<User?> loadCachedUser() async {
    final raw = await _auth.readUserJson();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return User.fromJson(raw);
  }

  Future<User> fetchUserById(String userId) async {
    final url = Uri.parse('$_base$_apiPrefix/GetUserById?userId=$userId');
    final res = await ApiHelper.get(url.toString());
    if (res.statusCode == 200) {
      final envelope = readResponse(json.decode(res.body));
      return User.fromJson(Map<String, dynamic>.from(envelope.data as Map));
    }
    throw Exception('Failed to load user');
  }

  Future<ResponseApi> updateProfile(User user, File? image) async {
    try {
      final url = Uri.parse('$_base$_apiPrefix/update');
      final request = http.MultipartRequest('PUT', url);

      if (image != null) {
        request.files.add(
          http.MultipartFile(
            'image',
            http.ByteStream(image.openRead().cast()),
            await image.length(),
            filename: _fileName(image.path),
          ),
        );
      }

      request.fields['user'] = json.encode(user.toJson());
      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();
      final data = json.decode(body) as Map<String, dynamic>;
      return ResponseApi.fromJson(data)..status = streamed.statusCode;
    } catch (e) {
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }

  Future<void> persistUser(User user) async {
    await _auth.saveUser(user);
  }
}
