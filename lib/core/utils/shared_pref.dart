import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bonilla_portal/core/session/portal_session.dart';

class SharedPref {
  /// Clave legacy; ya no escribir. Se borra en [clearAllSessions].
  static const legacyUserKey = 'user';

  static const logisticsTokenKey = 'logistics_token';
  static const logisticsUserKey = 'logistics_user';
  static const firebaseTokenKey = 'firebaseToken';
  static const logisticsSyncedFcmTokenKey = 'logistics_synced_fcm_token';

  void save(String key, value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(key, json.encode(value));
  }

  Future<void> saveAwaited(String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, json.encode(value));
  }

  void saveDeviceToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    print('Token de FCM: $token');
  }

  void saveFirebaseToken(String? token) {
    save(firebaseTokenKey, token);
  }

  Future<dynamic> read(String key) async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.getString(key) == null) return null;

    return json.decode(prefs.getString(key)!);
  }

  Future<bool> contains(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(key);
  }

  Future<bool> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.remove(key);
  }

  /// Borra todas las claves de sesión (logística, portal y legacy).
  Future<void> clearAllSessions() async {
    await remove(legacyUserKey);
    await remove(logisticsTokenKey);
    await remove(logisticsUserKey);
    await remove(firebaseTokenKey);
    await remove(logisticsSyncedFcmTokenKey);
    await remove('selected_app_role');
    await PortalSession.clear();
  }

  Future<void> logout(BuildContext? context) async {
    await clearAllSessions();
    if (context == null || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
  }
}
