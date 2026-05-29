import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:bonilla_portal/core/domain/user.dart';

/// Persistencia de la sesión del portal ASP.NET (pallets / transferencias).
class PortalSession {
  PortalSession._();

  static const String userKey = 'portal_user';

  static Future<void> save(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userKey, json.encode(user.toJson()));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(userKey);
  }

  static Future<User?> readUser() async {
    final prefs = await SharedPreferences.getInstance();
    final j = prefs.getString(userKey);
    if (j == null || j.isEmpty) return null;
    try {
      return User.fromJson(json.decode(j) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Hay sesión de portal guardada con usuario identificable.
  static Future<bool> hasPortalUser() async {
    final u = await readUser();
    return u != null && (u.id ?? '').isNotEmpty;
  }
}
