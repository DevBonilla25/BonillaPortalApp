import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_hub_page.dart';

/// Compatibilidad con rutas/importaciones previas.
class TransfersListPage extends StatelessWidget {
  const TransfersListPage({super.key});

  /// Ruta canónica (pestaña Transferencias).
  static const String routeName = PalletsHubRoutes.hubTransfers;

  @override
  Widget build(BuildContext context) {
    return const PalletsHubPage(initialTabIndex: 1);
  }
}
