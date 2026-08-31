import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/network/api_helper.dart';
import 'package:bonilla_portal/core/session/portal_session.dart';

/// Perfil de usuario: detalle remoto y actualización multipart (API ASP.NET).
class AccountRepository {
  static const _base = Environment.apiBonillaPortal;
  static const _apiPrefix = '/api/ApiAccess';

  static String _fileName(String path) {
    final normalized = path.replaceAll(r'\', '/');
    final i = normalized.lastIndexOf('/');
    return i == -1 ? normalized : normalized.substring(i + 1);
  }

  Future<User> fetchUserById(String userId) async {
    final url = Uri.parse('$_base$_apiPrefix/GetUserById?userId=$userId');
    final res = await ApiHelper.get(url.toString());
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as Map<String, dynamic>;
      return User.fromJson(data);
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
      return ResponseApi.fromJson(data);
    } catch (e) {
      return ResponseApi(title: 'Error', detail: e.toString(), status: 500);
    }
  }

  Future<void> persistPortalUser(User user) async {
    await PortalSession.save(user);
  }
}
