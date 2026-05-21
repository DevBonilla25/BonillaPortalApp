import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/navigation/app_drawer_item.dart';

/// Definición centralizada del menú lateral (una sola fuente de verdad).
class AppDrawerMenu {
  const AppDrawerMenu._();

  static List<AppDrawerItem> itemsFor(User? user) {
    return _allItems.where((item) => item.showFor(user)).toList();
  }

  static const List<AppDrawerItem> _allItems = [
    AppDrawerItem(
      title: 'Logistica',
      route: 'logistics/home',
      icon: Icons.local_shipping_outlined,
    ),
    AppDrawerItem(
      title: 'Catalogo',
      route: 'catalog/home',
      icon: Icons.storefront_outlined,
    ),
    AppDrawerItem(
      title: 'Pallets',
      route: 'pallets/list',
      assetIcon: 'assets/img/pallet.png',
    ),
    AppDrawerItem(
      title: 'Historial transferencias',
      route: 'transfers/list',
      icon: Icons.history,
    ),
    AppDrawerItem(
      title: 'Mi cuenta',
      route: 'user/account',
      icon: Icons.person,
    ),
    AppDrawerItem(
      title: 'Seleccionar rol',
      route: 'roles',
      icon: Icons.person_outline,
      visible: _hasMultipleRoles,
    ),
  ];

  static bool _hasMultipleRoles(User? user) =>
      (user?.rolesList ?? []).length > 1;
}
