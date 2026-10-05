import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/core/session/portal_session.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

/// Diálogo de confirmación y cierre de sesión compartido entre pantallas.
class LogoutHelper {
  LogoutHelper._();

  /// Muestra diálogo de confirmación. Si acepta, revoca el token en el
  /// backend (POST /api/v1/auth/logout) y limpia la sesión local.
  static Future<void> confirmAndLogout(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Está seguro de que desea cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancelar',
              style: TextStyle(color: MyColors.secondyColor),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: MyColors.primarycolor,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await ref.read(logisticsAuthRepositoryProvider).logout();
      await SharedPref().clearAllSessions();
      ref.invalidate(
        sessionUserProvider,
      ); // limpia la sesión del usuario ASP.NET de la aplicación
      ref.invalidate(
        logisticsSessionUserProvider,
      ); // limpia la sesión del usuario Laravel de la aplicación
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
      }
    }
  }

  /// Cierra únicamente la sesión ASP.NET usada por la edición Pallets.
  static Future<void> confirmAndLogoutPortal(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Está seguro de que desea cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancelar',
              style: TextStyle(color: MyColors.secondyColor),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: MyColors.primarycolor,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    await PortalSession.clear();
    ref.invalidate(sessionUserProvider);
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, 'login', (_) => false);
    }
  }
}
