import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_update_info.dart';

class AppUpdateService {
  AppUpdateService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  static const _enabledKey = 'android_update_enabled';
  static const _minimumBuildKey = 'android_min_build_number';
  static const _downloadUrlKey = 'android_update_url';
  static const _titleKey = 'android_update_title';
  static const _messageKey = 'android_update_message';

  final FirebaseRemoteConfig _remoteConfig;

  Future<AppUpdateInfo> checkForRequiredUpdate() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final currentBuildNumber = int.tryParse(packageInfo.buildNumber) ?? 0;

    await _remoteConfig.setDefaults(const {
      _enabledKey: false,
      _minimumBuildKey: 1,
      _downloadUrlKey: '',
      _titleKey: 'Actualizacion disponible',
      _messageKey:
          'Existe una nueva version de Bonilla Portal. Toca Descargar para instalar la version mas reciente.',
    });

    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 8),
        minimumFetchInterval: const Duration(minutes: 15),
      ),
    );

    try {
      await _remoteConfig.fetchAndActivate();
    } catch (_) {
      // Si no hay internet o Remote Config falla, se deja entrar para no bloquear
      // operacion por un problema temporal de consulta.
    }

    final enabled = _remoteConfig.getBool(_enabledKey);
    final minimumBuildNumber = _remoteConfig.getInt(_minimumBuildKey);

    return AppUpdateInfo(
      updateRequired: enabled && currentBuildNumber < minimumBuildNumber,
      currentBuildNumber: currentBuildNumber,
      minimumBuildNumber: minimumBuildNumber,
      title: _remoteConfig.getString(_titleKey),
      message: _remoteConfig.getString(_messageKey),
      downloadUrl: _remoteConfig.getString(_downloadUrlKey).trim(),
    );
  }
}
