import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  Future<void> save(String key, value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, json.encode(value));
  }

  void saveDeviceToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    print('Token de FCM: $token');

    // Guardar el token en Firestore o donde prefieras
  }

  /*
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
  print('Nuevo token de FCM: $newToken');
  // Actualiza el token en Firestore o donde prefieras
  });

   */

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

  void logout(BuildContext? context) async {
    await remove('user');
    if (context == null) return;
    Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
  }
}
