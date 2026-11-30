import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/auth/app_role.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/navigation/app_drawer_item.dart';
import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/features/logistics/presentation/vehicle_maintenance_orders_page.dart';

/// Definición centralizada del menú lateral (una sola fuente de verdad).
class AppDrawerMenu {
  const AppDrawerMenu._();

  static List<AppDrawerItem> itemsFor(User? user) {
    return _allItems.where((item) => item.showFor(user)).toList();
  }

  static const List<AppDrawerItem> _allItems = [
    AppDrawerItem(
      title: 'Pallets',
      route: PalletsHubRoutes.hub,
      assetIcon: 'assets/img/pallet.png',
    ),
    AppDrawerItem(
      title: 'Rutas de reparto',
      route: 'logistics/routes',
      icon: Icons.route_outlined,
      visible: _hasDriverRole,
    ),
    AppDrawerItem(
      title: 'Logistica',
      route: 'logistics/home',
      icon: Icons.local_shipping_outlined,
      visible: _hasDriverRole,
    ),
    AppDrawerItem(
      title: 'Órdenes de mantenimiento',
      route: VehicleMaintenanceOrdersPage.routeName,
      icon: Icons.build_outlined,
      visible: _hasDriverRole,
    ),
    AppDrawerItem(
      title: 'Productos',
      route: 'catalog/home',
      icon: Icons.storefront_outlined,
    ),
    AppDrawerItem(
      title: 'Inicio abastecimiento',
      route: 'supply/home',
      icon: Icons.home_outlined,
      visible: _hasSupplyRole,
    ),
    AppDrawerItem(
      title: 'Mis abastecimientos',
      route: 'supply/operations',
      icon: Icons.inventory_2_outlined,
      visible: _hasSupplyRole,
    ),
    AppDrawerItem(
      title: 'Historial abastecimiento',
      route: 'supply/history',
      icon: Icons.history,
      visible: _hasSupplyRole,
    ),
    AppDrawerItem(
      title: 'Mi cuenta',
      route: 'user/account',
      icon: Icons.person,
    ),
    AppDrawerItem(
      title: 'Seleccionar rol',
      route: 'roles',
      icon: Icons.switch_account_outlined,
      visible: _hasMultipleAppRoles,
    ),
  ];

  static bool _hasDriverRole(User? user) {
    if (user == null) return true;
    return AppRoleResolver.rolesFor(user).contains(AppRole.driver);
  }

  static bool _hasSupplyRole(User? user) {
    if (user == null) return false;
    return AppRoleResolver.rolesFor(user).contains(AppRole.externalDriver);
  }

  static bool _hasMultipleAppRoles(User? user) {
    if (user == null) return false;
    return AppRoleResolver.rolesFor(user).length > 1;
  }
}
