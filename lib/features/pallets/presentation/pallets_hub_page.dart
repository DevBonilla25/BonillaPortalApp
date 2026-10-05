import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/core/navigation/app_drawer.dart';
import 'package:bonilla_portal/core/navigation/app_drawer_item.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/core/utils/logout_helper.dart';
import 'package:bonilla_portal/core/widgets/pill_tab_bar.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_list_tab.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_list_tab.dart';

/// Hub unificado: pallets + transferencias (pestañas).
class PalletsHubPage extends ConsumerStatefulWidget {
  const PalletsHubPage({super.key, this.initialTabIndex = 0});

  /// 0 = Mis pallets, 1 = Transferencias.
  final int initialTabIndex;

  @override
  ConsumerState<PalletsHubPage> createState() => _PalletsHubPageState();
}

class _PalletsHubPageState extends ConsumerState<PalletsHubPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _palletsTabKey = GlobalKey<PalletsListTabState>();
  final _transfersTabKey = GlobalKey<TransfersListTabState>();

  @override
  void initState() {
    super.initState();
    final index = widget.initialTabIndex.clamp(0, 1);
    _tabController = TabController(length: 2, vsync: this, initialIndex: index);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openTransferCreate() async {
    final result = await Navigator.pushNamed(
      context,
      PalletsHubRoutes.createTransfer,
    );
    if (!mounted || result != true) return;
    await _onTransferCreated();
  }

  /// Tras crear transferencia: refresca listas y muestra pestaña Transferencias.
  Future<void> _onTransferCreated() async {
    await _refreshAfterSuccessfulOperation();
  }

  Future<void> _refreshAfterSuccessfulOperation() async {
    _tabController.animateTo(1);
    await Future.wait([
      _palletsTabKey.currentState?.refreshPallets() ?? Future.value(),
      _transfersTabKey.currentState?.refreshTransfersSilently() ??
          Future.value(),
    ]);
  }

  Future<void> _openReclameCreate() async {
    final result = await Navigator.pushNamed(
      context,
      PalletsHubRoutes.createReclame,
    );
    if (!mounted || result != true) return;
    await _refreshAfterSuccessfulOperation();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionUserProvider);
    final user = session.valueOrNull;
    final showReclame = user != null && user.rol != 'Cliente';
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: AppDrawer(
        user: user,
        items: const [
          AppDrawerItem(
            title: 'Pallets',
            route: PalletsHubRoutes.hub,
            assetIcon: 'assets/img/pallet.png',
          ),
          AppDrawerItem(
            title: 'Mi cuenta',
            route: 'user/account',
            icon: Icons.person_outline,
          ),
        ],
        onLogout: () => LogoutHelper.confirmAndLogoutPortal(context, ref),
      ),
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: MyColors.secondyColor,
        iconTheme: IconThemeData(color: MyColors.secondyColor),
        actionsIconTheme: IconThemeData(color: MyColors.secondyColor),
        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: MyColors.secondyColor,
          fontWeight: FontWeight.w500,
        ),
        title: const Text('Pallets'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _openTransferCreate,
            icon: const Icon(Icons.swap_horiz),
            iconSize: 34,
            tooltip: 'Transferir palet',
            color: MyColors.primarycolor,
          ),
          if (showReclame)
            IconButton(
              onPressed: _openReclameCreate,
              icon: const Icon(Icons.note_add),
              iconSize: 24,
              tooltip: 'Reclamar palet',
              color: MyColors.primarycolor,
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillTabBar(
            controller: _tabController,
            margin: const EdgeInsets.all(0),
            tabs: const [
              Tab(text: 'Mis pallets'),
              Tab(text: 'Transferencias'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                PalletsListTab(key: _palletsTabKey),
                TransfersListTab(
                  key: _transfersTabKey,
                  onOperationCompleted: _refreshAfterSuccessfulOperation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
