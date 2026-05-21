import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/shared_pref.dart';

/// Diálogo de confirmación y cierre de sesión compartido entre pantallas.
class LogoutHelper {
  LogoutHelper._();

  static Future<void> confirmAndLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Está seguro de que desea cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      SharedPref().logout(context);
    }
  }
}
