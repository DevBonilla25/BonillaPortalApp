import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/navigation/app_drawer.dart';
import 'package:bonilla_portal/core/widgets/network_status_chip.dart';
import 'package:bonilla_portal/core/widgets/connection_error_state.dart';
import 'package:bonilla_portal/core/utils/logout_helper.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_providers.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_summary_strip.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_sync_banner.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_tickets_section.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_notifications_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

/// Página principal por defecto tras el login (ruta `home`).
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _refreshTickets() async {
    if (!mounted) return;
    ref.read(logisticsTicketsRefreshSignalProvider.notifier).state++;
    ref.read(logisticsNotificationsRefreshSignalProvider.notifier).state++;
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshTickets();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(dashboardSessionUserProvider);
    final ticketsAsync = ref.watch(dashboardTicketsProvider);
    final unreadNotificationsAsync =
        ref.watch(logisticsUnreadNotificationsCountProvider);
    final cachedTickets = ticketsAsync.valueOrNull;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(
        user: userAsync.valueOrNull,
        onLogout: () => LogoutHelper.confirmAndLogout(context, ref),
      ),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 60,
          backgroundColor: MyColors.screenBackground,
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
                      horizontal: MediaQuery.sizeOf(context).width * 0.05,
                    ),
                    child: Image.asset(
                      'assets/img/banerPBonilla.png',
                      height: MediaQuery.sizeOf(context).height * 0.065,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const NetworkStatusChip(),
                _DashboardNotificationButton(
                  unreadCount: unreadNotificationsAsync.valueOrNull ?? 0,
                  onPressed: () =>
                      Navigator.pushNamed(context, 'logistics/notifications'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: cachedTickets != null
          ? _DashboardBody(
              tickets: cachedTickets,
              onRefresh: _refreshTickets,
            )
          : ticketsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _DashboardErrorState(
                error: error,
                onRetry: () => ref.invalidate(dashboardTicketsProvider),
              ),
              data: (tickets) => _DashboardBody(
                tickets: tickets,
                onRefresh: _refreshTickets,
              ),
            ),
    );
  }
}

class _DashboardErrorState extends StatelessWidget {
  const _DashboardErrorState({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error.toString().replaceFirst('Exception: ', '');
    final normalized = message.toLowerCase();
    final isConnectionError = normalized.contains('connection') ||
        normalized.contains('timeout') ||
        normalized.contains('socket') ||
        normalized.contains('network') ||
        normalized.contains('internet') ||
        normalized.contains('host lookup');

    return ConnectionErrorState(
      title: isConnectionError
          ? 'Sin buena señal de internet'
          : 'No pudimos cargar la informacion',
      message: isConnectionError
          ? 'Busca un lugar con mejor cobertura o activa tus datos moviles para volver a cargar tus entregas.'
          : message,
      onRetry: onRetry,
    );
  }
}

class _DashboardNotificationButton extends StatelessWidget {
  const _DashboardNotificationButton({
    required this.unreadCount,
    required this.onPressed,
  });

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.notifications_none_outlined,
            color: MyColors.secondyColor,
            size: 28,
          ),
          if (unreadCount > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: MyColors.primarycolor,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  unreadCount > 9 ? '9+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.tickets,
    required this.onRefresh,
  });

  final List<LogisticsTicket> tickets;
  final Future<void> Function() onRefresh;

  /// Mitad del alto del chip de sync (~48px) para centrarlo en el borde del summary.
  static const _syncOverlap = 24.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: MyColors.screenBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              DashboardSummaryStrip(
                summary: DashboardTicketSummary.fromTickets(tickets),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: -_syncOverlap,
                child: DashboardSyncBanner(
                  pendingCount: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: _syncOverlap),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: MyColors.screenBackground,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: DashboardTicketsSection(
                tickets: tickets,
                onRefresh: onRefresh,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
