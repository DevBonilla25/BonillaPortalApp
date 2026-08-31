import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_api_paths.dart';

class LogisticsFcmTokenSyncService {
  LogisticsFcmTokenSyncService({
    Dio? dio,
    FirebaseMessaging? messaging,
    SharedPref? prefs,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: Environment.apiLogistics,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
                headers: {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
                validateStatus: (code) => code != null,
              ),
            ),
        _messaging = messaging ?? FirebaseMessaging.instance,
        _prefs = prefs ?? SharedPref();

  final Dio _dio;
  final FirebaseMessaging _messaging;
  final SharedPref _prefs;

  Future<bool> syncIfPossible({bool force = false}) async {
    final logisticsToken = await _readText(SharedPref.logisticsTokenKey);
    if (logisticsToken == null) return false;

    final fcmToken = await _messaging.getToken();
    if (fcmToken == null || fcmToken.isEmpty) return false;

    final syncFingerprint = '$logisticsToken::$fcmToken';
    if (!force) {
      final lastSynced =
          await _readText(SharedPref.logisticsSyncedFcmTokenKey);
      if (lastSynced == syncFingerprint) return true;
    }

    try {
      final response = await _dio.post(
        LogisticsApiPaths.driverFcmToken,
        data: {
          'token': fcmToken,
          'platform': _platformName(),
        },
        options: Options(headers: {'Authorization': 'Bearer $logisticsToken'}),
      );
      final code = response.statusCode ?? 0;
      if (code < 200 || code >= 300) return false;

      _prefs.save(SharedPref.logisticsSyncedFcmTokenKey, syncFingerprint);
      return true;
    } on DioException {
      return false;
    }
  }

  Future<void> clearSyncedToken() async {
    await _prefs.remove(SharedPref.logisticsSyncedFcmTokenKey);
  }

  Future<String?> _readText(String key) async {
    final value = await _prefs.read(key);
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  String _platformName() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.fuchsia:
        return 'fuchsia';
    }
  }
}
