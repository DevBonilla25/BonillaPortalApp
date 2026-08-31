import 'package:flutter_test/flutter_test.dart';

import 'package:bonilla_portal/core/auth/app_role.dart';
import 'package:bonilla_portal/core/domain/user.dart';

void main() {
  test('reconoce equivalencias del chofer externo', () {
    for (final role in [
      'external_driver',
      'extern_driver',
      'chofer_externo',
    ]) {
      final roles = AppRoleResolver.rolesFor(User(rolesList: [role]));
      expect(roles, [AppRole.externalDriver]);
    }
  });

  test('muestra selector cuando tiene driver y external_driver', () {
    final roles = AppRoleResolver.rolesFor(
      User(rolesList: ['driver', 'external_driver']),
    );

    expect(roles, [AppRole.driver, AppRole.externalDriver]);
  });

  test('otros roles no habilitan módulos operativos', () {
    final roles = AppRoleResolver.rolesFor(
      User(rolesList: ['admin', 'warehouse']),
    );

    expect(roles, isEmpty);
  });
}
