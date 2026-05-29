import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/navigation/app_drawer_item.dart';
import 'package:bonilla_portal/core/navigation/app_drawer_menu.dart';
import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

/// Drawer reutilizable para dashboard, catálogo y otras pantallas con menú global.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({
    super.key,
    required this.user,
    required this.onLogout,
    this.items,
    this.replaceStackOnNavigate = false,
  });

  final User? user;
  final VoidCallback onLogout;

  /// Menú personalizado; si es null, usa [AppDrawerMenu.itemsFor].
  final List<AppDrawerItem>? items;

  /// Si es true, usa [Navigator.pushNamedAndRemoveUntil] (útil para cambio de rol).
  final bool replaceStackOnNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuItems = items ?? AppDrawerMenu.itemsFor(user);
    final logisticsUser = ref.watch(logisticsSessionUserProvider).valueOrNull;

    return Drawer(
      width: 272,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _AppDrawerHeader(user: logisticsUser ?? user),
          ...menuItems.map(
            (item) => _AppDrawerTile(
              item: item,
              replaceStack: replaceStackOnNavigate || item.route == 'roles',
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: MyColors.primarycolor),
            title: Text(
              'Cerrar sesión',
              style: TextStyle(color: MyColors.secondyColor),
            ),
            onTap: () {
              Navigator.pop(context);
              onLogout();
            },
          ),
        ],
      ),
    );
  }
}

class _AppDrawerHeader extends StatelessWidget {
  const _AppDrawerHeader({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final nombres = user?.nombres ?? '';
    final apellidos = user?.apellidos ?? '';
    final nombre = '$nombres $apellidos'.trim();
    final rol = (user?.rol ?? '').trim().toLowerCase();
    final inicial = nombres.isNotEmpty && apellidos.isNotEmpty
        ? '${nombres[0]}${apellidos[0]}'.toUpperCase()
        : '?';

    return Container(
      width: double.infinity,
      color: MyColors.primarycolor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          //height: 88,
          height: 160,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: MyColors.secondyColor,
                  child: Text(
                    inicial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rol.isEmpty ? 'Hola' : 'Hola, $rol',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nombre.isEmpty ? 'Usuario' : nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppDrawerTile extends StatelessWidget {
  const _AppDrawerTile({
    required this.item,
    required this.replaceStack,
  });

  final AppDrawerItem item;
  final bool replaceStack;

  void _onTap(BuildContext context) {
    Navigator.pop(context);

    final route = PalletsHubRoutes.isHubRoute(item.route)
        ? PalletsHubRoutes.hub
        : item.route;

    if (replaceStack) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        route,
        (_) => false,
      );
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => _onTap(context),
      title: Text(
        item.title,
        style: TextStyle(color: MyColors.secondyColor),
      ),
      trailing: item.assetIcon != null
          ? Image.asset(item.assetIcon!, width: 30, height: 30)
          : Icon(item.icon, color: MyColors.primarycolor),
    );
  }
}
