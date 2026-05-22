import 'package:flutter/material.dart';

import 'package:bonilla_portal/features/pallets/presentation/pallets_hub_page.dart';

/// Compatibilidad con importaciones previas; delega en [PalletsHubPage].
class PalletsListPage extends StatelessWidget {
  const PalletsListPage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  Widget build(BuildContext context) {
    return PalletsHubPage(initialTabIndex: initialTabIndex);
  }
}
