import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';

/// Generador de rutas para nombres dinámicos (hub con query, alias legacy).
abstract final class AppRouteGenerator {
  AppRouteGenerator._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return PalletsHubRoutes.buildHubRoute(settings);
  }
}
