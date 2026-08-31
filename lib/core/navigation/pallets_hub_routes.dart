import 'package:flutter/material.dart';

import 'package:bonilla_portal/features/pallets/presentation/pallets_hub_page.dart';

/// Pestañas del hub de pallets.
enum PalletsHubTab {
  pallets,
  transfers,
}

/// Argumentos opcionales al navegar al hub (alternativa al query `tab`).
class PalletsHubRouteArgs {
  const PalletsHubRouteArgs({this.tab = PalletsHubTab.pallets});

  final PalletsHubTab tab;
}

/// Rutas y utilidades del hub pallets + transferencias.
abstract final class PalletsHubRoutes {
  PalletsHubRoutes._();

  /// Ruta canónica del hub.
  static const String hub = 'pallets/hub';

  static const String hubPallets = 'pallets/hub?tab=pallets';
  static const String hubTransfers = 'pallets/hub?tab=transfers';

  static const String createTransfer = 'transfers/create';
  static const String createReclame = 'reclame/create';

  /// Alias legacy (compatibilidad).
  static const String legacyPalletsList = 'pallets/list';
  static const String legacyUserPalletsList = 'user/pallets/list';
  static const String legacyTransfersList = 'transfers/list';

  static const Set<String> _legacyHubRoutes = {
    legacyPalletsList,
    legacyUserPalletsList,
    legacyTransfersList,
  };

  static bool isHubRoute(String? name) {
    if (name == null || name.isEmpty) return false;
    final path = _pathFromName(name);
    return path == hub || _legacyHubRoutes.contains(name);
  }

  static int tabIndexFromSettings(RouteSettings settings) {
    final args = settings.arguments;
    if (args is PalletsHubRouteArgs) {
      return args.tab == PalletsHubTab.transfers ? 1 : 0;
    }

    final name = settings.name ?? '';
    if (name == legacyTransfersList) return 1;
    if (_legacyHubRoutes.contains(name) && name != legacyTransfersList) {
      return 0;
    }

    final uri = _uriFromName(name);
    final tab = uri.queryParameters['tab']?.toLowerCase();
    if (tab == 'transfers') return 1;
    if (tab == 'pallets') return 0;
    return 0;
  }

  static Route<dynamic>? buildHubRoute(RouteSettings settings) {
    final name = settings.name;
    if (name == null || !isHubRoute(name)) return null;

    final tabIndex = tabIndexFromSettings(settings);
    return MaterialPageRoute<void>(
      settings: RouteSettings(
        name: tabIndex == 1 ? hubTransfers : hubPallets,
        arguments: settings.arguments,
      ),
      builder: (_) => PalletsHubPage(initialTabIndex: tabIndex),
    );
  }

  static String routeForTab(PalletsHubTab tab) {
    return tab == PalletsHubTab.transfers ? hubTransfers : hubPallets;
  }

  static Future<T?> pushHub<T>(
    BuildContext context, {
    PalletsHubTab tab = PalletsHubTab.pallets,
  }) {
    return Navigator.pushNamed<T>(context, routeForTab(tab));
  }

  static String _pathFromName(String name) {
    final uri = _uriFromName(name);
    return uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
  }

  static Uri _uriFromName(String name) {
    if (name.contains('://')) return Uri.parse(name);
    return Uri.parse(name.startsWith('/') ? name : '/$name');
  }
}
