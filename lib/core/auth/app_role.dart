import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';

enum AppRole { driver, externalDriver }

extension AppRoleX on AppRole {
  String get storageValue => switch (this) {
        AppRole.driver => 'driver',
        AppRole.externalDriver => 'external_driver',
      };

  String get label => switch (this) {
        AppRole.driver => 'Entregas',
        AppRole.externalDriver => 'Abastecimiento',
      };

  String get homeRoute => switch (this) {
        AppRole.driver => 'home',
        AppRole.externalDriver => 'supply/home',
      };
}

class AppRoleResolver {
  const AppRoleResolver._();

  static List<AppRole> rolesFor(User user) {
    final values = <String>{
      ...user.rolesList,
      if ((user.rol ?? '').isNotEmpty) ...user.rol!.split(','),
    }.map(_normalize).toSet();
    return [
      if (values.any(const {'driver', 'chofer'}.contains)) AppRole.driver,
      if (values.any(const {
        'external_driver',
        'extern_driver',
        'chofer_externo',
      }.contains))
        AppRole.externalDriver,
    ];
  }

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('-', '_')
      .replaceAll(' ', '_');
}

class AppRoleSession {
  const AppRoleSession._();
  static const key = 'selected_app_role';

  static Future<void> save(AppRole role) =>
      SharedPref().saveAwaited(key, role.storageValue);

  static Future<AppRole?> read() async {
    final value = await SharedPref().read(key);
    for (final role in AppRole.values) {
      if (role.storageValue == value) return role;
    }
    return null;
  }
}

class AppEntryRoute {
  const AppEntryRoute._();

  static Future<String> forUser(User user) async {
    final roles = AppRoleResolver.rolesFor(user);
    if (roles.isEmpty) return 'roles';
    if (roles.length == 1) {
      await AppRoleSession.save(roles.first);
      return roles.first.homeRoute;
    }
    final selected = await AppRoleSession.read();
    return selected != null && roles.contains(selected)
        ? selected.homeRoute
        : 'roles';
  }
}
