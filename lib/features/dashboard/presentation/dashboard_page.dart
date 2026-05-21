import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/navigation/app_drawer.dart';
import 'package:bonilla_portal/core/widgets/network_status_chip.dart';
import 'package:bonilla_portal/core/utils/logout_helper.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_mock_data.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_providers.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_summary_strip.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_sync_banner.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_tickets_section.dart';

/// Página principal por defecto tras el login (ruta `home`).
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  static const _bodyBackground = Color(0xFFEDECF2);

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(dashboardSessionUserProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(
        user: userAsync.valueOrNull,
        onLogout: () => LogoutHelper.confirmAndLogout(context),
      ),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 60,
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: MyColors.secondyColor, size: 28),
          flexibleSpace: SafeArea(
            child: Row(
              children: [
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu),
                    color: MyColors.secondyColor,
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width * 0.07,
                    ),
                    child: Image.asset(
                      'assets/img/banerPBonilla.png',
                      height: MediaQuery.sizeOf(context).height * 0.065,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const NetworkStatusChip(),
              ],
            ),
          ),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (_) => const _DashboardBody(),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  /// Mitad del alto del chip de sync (~48px) para centrarlo en el borde del summary.
  static const _syncOverlap = 24.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _DashboardPageState._bodyBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Stack(
            clipBehavior: Clip.none,
            children: [
              DashboardSummaryStrip(summary: DashboardMockData.summary),
              Positioned(
                left: 0,
                right: 0,
                bottom: -_syncOverlap,
                child: DashboardSyncBanner(
                  pendingCount: DashboardMockData.pendingSyncEvents,
                ),
              ),
            ],
          ),
          const SizedBox(height: _syncOverlap),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: _DashboardPageState._bodyBackground,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: const DashboardTicketsSection(),
            ),
          ),
        ],
      ),
    );
  }
}
