import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/domain/user.dart';

/// Entrada del menú lateral de la app.
class AppDrawerItem {
  const AppDrawerItem({
    required this.title,
    required this.route,
    this.icon,
    this.assetIcon,
    this.visible,
  }) : assert(icon != null || assetIcon != null);

  final String title;
  final String route;
  final IconData? icon;
  final String? assetIcon;

  /// Si es null, el ítem siempre se muestra.
  final bool Function(User? user)? visible;

  bool showFor(User? user) => visible?.call(user) ?? true;
}
