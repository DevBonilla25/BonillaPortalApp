import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/core/auth/app_role.dart';
import 'package:bonilla_portal/core/navigation/app_drawer.dart';
import 'package:bonilla_portal/core/navigation/app_drawer_item.dart';
import 'package:bonilla_portal/core/utils/logout_helper.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/network_status_chip.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/features/supply/domain/supply_operation.dart';
import 'package:bonilla_portal/features/supply/presentation/supply_providers.dart';

class SupplyDashboardPage extends ConsumerWidget {
  const SupplyDashboardPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.read(supplyRefreshProvider.notifier).state++;
    await ref.read(supplyOperationsProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(logisticsSessionUserProvider);
    final operationsAsync = ref.watch(supplyOperationsProvider);
    final user = userAsync.valueOrNull;
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      drawer: AppDrawer(
        user: user,
        replaceStackOnNavigate: false,
        items: [
          const AppDrawerItem(
            title: 'Inicio',
            route: 'supply/home',
            icon: Icons.home_outlined,
          ),
          const AppDrawerItem(
            title: 'Mis abastecimientos',
            route: 'supply/operations',
            icon: Icons.inventory_2_outlined,
          ),
          const AppDrawerItem(
            title: 'Historial',
            route: 'supply/history',
            icon: Icons.history,
          ),
          const AppDrawerItem(
            title: 'Perfil',
            route: 'user/account',
            icon: Icons.person_outline,
          ),
          if (user != null && AppRoleResolver.rolesFor(user).length > 1)
            const AppDrawerItem(
              title: 'Rol',
              route: 'roles',
              icon: Icons.switch_account_outlined,
            ),
        ],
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
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            operationsAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => SliverFillRemaining(
                child: _ErrorState(
                  error: error.toString(),
                  onRetry: () => _refresh(ref),
                ),
              ),
              data: (operations) => SliverList.list(
                children: _content(context, operations),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, List<SupplyOperation> operations) {
    final active = operations
        .where((item) => !item.isFinished && item.status != 'planned')
        .toList();
    final upcoming =
        operations.where((item) => item.status == 'planned').toList();
    final completed = operations.where((item) => item.isFinished).toList();
    return [
      _Summary(
        active: active.length,
        upcoming: upcoming.length,
        completed: completed.length,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(15, 16, 15, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (active.isEmpty)
              const _EmptyCard(message: 'No tienes una operación activa.')
            else
              _ActiveCard(operation: active.first),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: Text(
                  'Próximas operaciones',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MyColors.secondyColor),
                ),
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(context, 'supply/operations'),
                child: Text(
                  'Ver todas ›',
                  style: TextStyle(
                    color: MyColors.primarycolor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            if (upcoming.isEmpty)
              const _EmptyCard(message: 'No hay operaciones próximas.')
            else
              ...upcoming.take(3).map(
                    (operation) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _UpcomingCard(operation: operation),
                    ),
                  ),
          ],
        ),
      ),
    ];
  }
}

/// Misma franja azul del dashboard; mantiene los iconos de abastecimiento.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.active,
    required this.upcoming,
    required this.completed,
  });

  final int active;
  final int upcoming;
  final int completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: MyColors.secondyColor,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      child: Row(
        children: [
          _SummaryItem(
            icon: Icons.local_shipping_outlined,
            value: active,
            label: 'Operación activa',
          ),
          const SizedBox(width: 8),
          _SummaryItem(
            icon: Icons.event_available_outlined,
            value: upcoming,
            label: 'Próximas',
          ),
          const SizedBox(width: 8),
          _SummaryItem(
            icon: Icons.inventory_2_outlined,
            value: completed,
            label: 'Completadas',
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.9)),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _ActiveCard extends StatelessWidget {
  const _ActiveCard({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) {
    final action = operation.nextAction;
    final index = supplyStatusOrder.indexOf(operation.status);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'OPERACIÓN ACTIVA',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xff53647b),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              _StatusChip(operation.status, large: true),
              const SizedBox(width: 8),
              Text(
                operation.code,
                style: TextStyle(
                  color: MyColors.secondyColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _DataLine(
            Icons.location_on_outlined,
            'Origen',
            operation.origin,
          ),
          _DataLine(
            Icons.factory_outlined,
            operation.plantName.isEmpty ? 'Planta' : operation.plantName,
            operation.destination,
          ),
          _DataLine(
            Icons.schedule,
            'Salida programada',
            _date(operation.scheduledDeparture),
          ),
          if (operation.scheduledArrival != null)
            Padding(
              padding: const EdgeInsets.only(left: 26, bottom: 10),
              child: Text(
                'Llegada estimada: ${_date(operation.scheduledArrival)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xff53647b),
                ),
              ),
            ),
          if (operation.vehicle.isNotEmpty)
            _DataLine(
              Icons.local_shipping_outlined,
              'Vehículo',
              operation.vehicle,
            ),
          if (operation.observations.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xfffff7e6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xffffcc73)),
              ),
              child: Text(
                'Observación: ${operation.observations}',
                style: const TextStyle(fontSize: 14, height: 1.35),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var step = 0;
                  step < supplyStatusOrder.length;
                  step++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 6,
                    decoration: BoxDecoration(
                      color: index >= 0 && step <= index
                          ? MyColors.primarycolor
                          : const Color(0xffe7ecf1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                if (step < supplyStatusOrder.length - 1)
                  const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 14),
          if (action != null)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  'supply/detail',
                  arguments: operation.id,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: MyColors.primarycolor,
                  padding: const EdgeInsets.all(15),
                ),
                child: Text(
                  'Continuar Recorrido   ➜',
                  //  '${action.label}   ➜',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.operation});

  final SupplyOperation operation;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        'supply/detail',
        arguments: operation.id,
      ),
      child: _Card(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        operation.code,
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(operation.status),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    operation.plantName.isNotEmpty
                        ? operation.plantName
                        : operation.destination,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _date(operation.scheduledDeparture),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xff53647b),
                    ),
                  ),
                  if (operation.vehicle.isNotEmpty)
                    Text(
                      operation.vehicle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xff53647b),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffd5dde6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status, {this.large = false});

  final String status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 8,
        vertical: large ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: MyColors.primarycolor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        supplyStatusLabel(status),
        style: TextStyle(
          fontSize: large ? 12 : 9,
          color: MyColors.primarycolor,
          fontWeight: large ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}

class _DataLine extends StatelessWidget {
  const _DataLine(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xff53647b)),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff53647b),
                  ),
                ),
                Text(
                  value.isEmpty ? 'No informado' : value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: MyColors.secondyColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(message),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 44),
            const SizedBox(height: 12),
            Text(
              error.replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

String _date(DateTime? value) {
  if (value == null) return 'No informado';
  return DateFormat("EEE d · HH:mm", 'es').format(value.toLocal());
}
