import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_providers.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_ticket_card.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_summary_strip.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/delivery_routes_providers.dart';

class DashboardJourneySection extends ConsumerStatefulWidget {
  const DashboardJourneySection({
    super.key,
    required this.data,
    required this.onRefresh,
    required this.selected,
  });
  final DashboardJourneyData data;
  final Future<void> Function() onRefresh;
  final DashboardSection selected;
  @override
  ConsumerState<DashboardJourneySection> createState() => _State();
}

class _State extends ConsumerState<DashboardJourneySection> {
  bool submitting = false;
  @override
  Widget build(BuildContext context) => switch (widget.selected) {
    DashboardSection.assigned => _assigned(),
    DashboardSection.route => _route(),
    DashboardSection.pickups => _pickups(),
    DashboardSection.novelties => _novelties(),
  };
  Widget _assigned() {
    final tickets = widget.data.assignedTickets;
    if (tickets.isEmpty) return _empty('No hay tickets pendientes de despacho');
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: tickets.length,
        itemBuilder: (context, index) {
          final item = DashboardTicketItem.fromLogisticsTicket(tickets[index]);
          return DashboardTicketCard(
            ticket: item,
            onTap: () => _openTicket(tickets[index]),
          );
        },
      ),
    );
  }

  Widget _beforeStart() {
    final tickets = widget.data.readyTickets;
    final pickups = widget.data.readyPickups;
    if (tickets.isEmpty &&
        pickups.isEmpty &&
        widget.data.assignedTickets.isEmpty) {
      return _empty(
        'No hay entregas ni retiros asignados para iniciar una ruta.',
      );
    }
    var sequence = 0;
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: MyColors.outline),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: MyColors.secondyColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.data.readyVehicle.isEmpty
                                  ? 'Vehiculo asignado al iniciar'
                                  : widget.data.readyVehicle,
                              style: TextStyle(
                                color: MyColors.secondyColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            'Antes de salir',
                            style: TextStyle(
                              color: MyColors.primarycolor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _metric(
                              '${tickets.length}',
                              'Entregas listas',
                            ),
                          ),
                          Expanded(
                            child: _metric(
                              '${pickups.length}',
                              'Retiros asignados',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'SECUENCIA PREVIA DE ACTIVIDADES',
                  style: TextStyle(
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ...tickets.map((ticket) {
                  sequence++;
                  return _readyDelivery(ticket, sequence);
                }),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: submitting ? null : _startRoute,
                icon: submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.play_arrow),
                label: const Text('Iniciar ruta'),
                style: FilledButton.styleFrom(
                  backgroundColor: MyColors.secondyColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _readyDelivery(LogisticsTicket ticket, int sequence) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: DashboardTicketCard(
      ticket: DashboardTicketItem.fromLogisticsTicket(ticket),
      onTap: () => _openTicket(ticket),
    ),
  );
  Widget _readyPickup(dynamic pickup, int sequence) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          'logistics/pickup/detail',
          arguments: pickup,
        ),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: MyColors.outline),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: MyColors.primarycolor,
                foregroundColor: Colors.white,
                child: Text('$sequence'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RETIRO',
                      style: TextStyle(
                        color: MyColors.primarycolor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      pickup.customerName.isEmpty
                          ? 'Orden de retiro'
                          : pickup.customerName,
                      style: TextStyle(
                        color: MyColors.secondyColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (pickup.address.isNotEmpty)
                      Text(
                        pickup.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: MyColors.secondyColorOpacity,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: MyColors.secondyColorOpacity),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _route() {
    final route = widget.data.currentRoute;
    if (route == null) return _beforeStart();
    final started = route.status != DeliveryRouteStatus.planned;
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              children: [
                _routeHeader(route, started),
                const SizedBox(height: 12),
                Text(
                  started ? 'SECUENCIA DE LA RUTA' : 'ACTIVIDADES LISTAS',
                  style: TextStyle(
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (route.tasks.isEmpty)
                  _inlineEmpty(
                    'Los tickets deben estar despachados para formar parte de la salida.',
                  ),
                ...route.tasks
                    .where(
                      (task) => task.type == DeliveryRouteTaskType.delivery,
                    )
                    .map((task) => _taskCard(route, task)),
                if (started &&
                    route.nextAction == null &&
                    route.nextPendingTask != null)
                  _pendingRouteNotice(),
                if (started) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _novelty(route),
                    icon: const Icon(Icons.report_problem_outlined),
                    label: const Text('Reportar novedad general'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MyColors.redColor,
                      side: BorderSide(color: MyColors.redColor),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!started || route.nextAction != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: submitting
                      ? null
                      : () => started ? _routeEvent(route) : _startRoute(),
                  icon: submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(started ? Icons.arrow_forward : Icons.play_arrow),
                  label: Text(
                    started
                        ? (route.nextAction?.label ??
                              'Ruta sin acciones pendientes')
                        : 'Iniciar ruta',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: MyColors.secondyColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _routeHeader(DeliveryRoute route, bool started) {
    final total = route.tasks.length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: MyColors.outline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping_outlined, color: MyColors.secondyColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  route.vehicle.isEmpty
                      ? 'Vehiculo por asignar'
                      : route.vehicle,
                  style: TextStyle(
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                route.status.label,
                style: TextStyle(
                  color: MyColors.primarycolor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _metric('${route.deliveryCount}', 'Entregas listas'),
              ),
              Expanded(child: _metric('${route.pickupCount}', 'Retiros')),
              if (started)
                Expanded(
                  child: _metric('${route.completedTasks}/$total', 'Progreso'),
                ),
            ],
          ),
          if (started && total > 0) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: route.completedTasks / total,
              backgroundColor: MyColors.outline,
              color: MyColors.primarycolor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _pendingRouteNotice() => Container(
    margin: const EdgeInsets.only(top: 4, bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: MyColors.primarycolor),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: MyColors.primarycolor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Completa todas las entregas y retiros antes de iniciar el retorno a bodega.',
            style: TextStyle(
              color: MyColors.secondyColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
  Widget _metric(String value, String label) => Column(
    children: [
      Text(
        value,
        style: TextStyle(
          color: MyColors.secondyColor,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(color: MyColors.secondyColorOpacity, fontSize: 11),
      ),
    ],
  );
  Widget _taskCard(DeliveryRoute route, DeliveryRouteTask task) {
    final next = route.nextPendingTask?.id == task.id;
    final pickup = task.type == DeliveryRouteTaskType.pickup;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => pickup ? _openPickup(task) : _openTaskTicket(task),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: next ? MyColors.primarycolor : MyColors.outline,
                width: next ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: pickup
                      ? MyColors.primarycolor
                      : MyColors.screenBackground,
                  foregroundColor: pickup ? Colors.white : MyColors.secondyColor,
                  child: Icon(
                    pickup
                        ? Icons.inventory_2_outlined
                        : Icons.receipt_long_outlined,
                        // : Icons.assignment_outlined,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (next)
                        Text(
                          'SIGUIENTE ACTIVIDAD',
                          style: TextStyle(
                            color: MyColors.primarycolor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      Text(
                        '${task.sequence}. ${pickup ? 'RETIRO' : 'ENTREGA'}',
                        style: TextStyle(
                          color: pickup
                              ? MyColors.primarycolor
                              : MyColors.secondyColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        task.title,
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (task.address.isNotEmpty)
                        Text(
                          task.address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: MyColors.secondyColorOpacity,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  task.isCompleted ? Icons.check_circle : Icons.chevron_right,
                  color: task.isCompleted
                      ? MyColors.primarycolor
                      : MyColors.secondyColorOpacity,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pickups() {
    final route = widget.data.currentRoute;
    if (route == null) {
      final pickups = widget.data.readyPickups;
      if (pickups.isEmpty) return _empty('No hay retiros asignados.');
      return RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            ...pickups.asMap().entries.map(
              (entry) => _readyPickup(entry.value, entry.key + 1),
            ),
          ],
        ),
      );
    }
    final pickups = route.tasks
        .where((task) => task.type == DeliveryRouteTaskType.pickup)
        .toList();
    if (pickups.isEmpty) return _empty('No hay retiros en esta ruta.');
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          Text(
            'RETIROS DE LA RUTA',
            style: TextStyle(
              color: MyColors.secondyColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...pickups.map((task) => _taskCard(route, task)),
        ],
      ),
    );
  }

  Widget _novelties() {
    final route = widget.data.currentRoute;
    final items = route?.novelties ?? const <Map<String, dynamic>>[];
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (route != null)
            OutlinedButton.icon(
              onPressed: () => _novelty(route),
              icon: const Icon(Icons.add_alert_outlined),
              label: const Text('Reportar novedad general'),
              style: OutlinedButton.styleFrom(
                foregroundColor: MyColors.redColor,
              ),
            ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            _inlineEmpty('No hay novedades generales registradas.'),
          ...items.map(
            (item) => Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(
                  Icons.report_problem_outlined,
                  color: MyColors.redColor,
                ),
                title: Text(
                  (item['reason_name'] ?? item['reason'] ?? 'Novedad')
                      .toString(),
                ),
                subtitle: Text((item['description'] ?? '').toString()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(String text) => RefreshIndicator(
    onRefresh: widget.onRefresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 90, 16, 16),
      children: [
        Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MyColors.secondyColorOpacity,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
  Widget _inlineEmpty(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: MyColors.secondyColorOpacity),
      ),
    ),
  );
  Future<void> _startRoute() async {
    setState(() => submitting = true);
    try {
      final location = await ref
          .read(logisticsLocationServiceProvider)
          .current();
      await ref
          .read(deliveryRoutesRepositoryProvider)
          .startRoute(location: location);
      await _refresh();
      _message(
        location == null
            ? 'Ruta iniciada sin ubicacion. Revisa el permiso GPS.'
            : 'Ruta iniciada correctamente.',
      );
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> _routeEvent(DeliveryRoute route) async {
    final action = route.nextAction;
    if (action == null) return;
    setState(() => submitting = true);
    try {
      final location = await ref
          .read(logisticsLocationServiceProvider)
          .current();
      await ref
          .read(deliveryRoutesRepositoryProvider)
          .registerEvent(routeId: route.id, action: action, location: location);
      await _refresh();
      _message(action.label);
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> _openTicket(LogisticsTicket ticket) async {
    await Navigator.pushNamed(
      context,
      'logistics/ticket/detail',
      arguments: LogisticsTicket(id: ticket.id, code: ticket.code),
    );
    _refresh();
  }

  Future<void> _openTaskTicket(DeliveryRouteTask task) async {
    if (task.ticket == null) return;
    await Navigator.pushNamed(
      context,
      'logistics/ticket/detail',
      arguments: {
        'ticket': task.ticket,
        'requires_driver_action': !task.isResolved && task.requiresDriverAction,
      },
    );
    await _refresh();
  }

  Future<void> _openPickup(DeliveryRouteTask task) async {
    if (task.pickup == null) return;
    await Navigator.pushNamed(
      context,
      'logistics/pickup/detail',
      arguments: {
        'pickup_order': task.pickup,
        'requires_driver_action': !task.isResolved && task.requiresDriverAction,
      },
    );
    _refresh();
  }

  Future<void> _novelty(DeliveryRoute route) async {
    final ok = await Navigator.pushNamed(
      context,
      'logistics/route/novelty',
      arguments: route,
    );
    if (ok == true) {
      _refresh();
      _message('Novedad registrada.');
    }
  }

  Future<void> _refresh() => widget.onRefresh();

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }
}
