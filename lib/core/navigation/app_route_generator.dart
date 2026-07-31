import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/features/supply/presentation/supply_detail_page.dart';
import 'package:bonilla_portal/features/supply/presentation/supply_incident_page.dart';

/// Generador de rutas para nombres dinámicos (hub con query, alias legacy).
abstract final class AppRouteGenerator {
  AppRouteGenerator._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == 'supply/detail') {
      final id = settings.arguments?.toString() ?? '';
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => SupplyDetailPage(operationId: id),
      );
    }
    if (settings.name == 'supply/incident') {
      final id = settings.arguments?.toString() ?? '';
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => SupplyIncidentPage(operationId: id),
      );
    }
    return PalletsHubRoutes.buildHubRoute(settings);
  }
}
