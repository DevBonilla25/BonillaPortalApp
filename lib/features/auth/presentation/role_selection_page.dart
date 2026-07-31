import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/auth/app_role.dart';
import 'package:bonilla_portal/core/utils/logout_helper.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class RoleSelectionPage extends ConsumerWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(logisticsSessionUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar rol'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => LogoutHelper.confirmAndLogout(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (user) {
          final roles = AppRoleResolver.rolesFor(user);
          if (roles.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Tu usuario no tiene un rol habilitado para ingresar a la aplicación.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('¿Cómo deseas ingresar?',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Puedes cambiar esta selección luego desde el menú Rol.'),
              const SizedBox(height: 24),
              for (final role in roles) ...[
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: Icon(
                      role == AppRole.externalDriver
                          ? Icons.inventory_2_outlined
                          : Icons.local_shipping_outlined,
                      size: 34,
                    ),
                    title: Text(role.label,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(role == AppRole.externalDriver
                        ? 'Operaciones de abastecimiento asignadas'
                        : 'Entregas y distribución asignadas'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await AppRoleSession.save(role);
                      if (!context.mounted) return;
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        role.homeRoute,
                        (_) => false,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}
