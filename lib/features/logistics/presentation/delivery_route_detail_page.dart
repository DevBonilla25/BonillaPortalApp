import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/connection_error_state.dart';
import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/delivery_routes_providers.dart';

class DeliveryRouteDetailPage extends ConsumerWidget {
  const DeliveryRouteDetailPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = ModalRoute.of(context)?.settings.arguments as DeliveryRoute?;
    final id = seed?.id ?? '';
    final provider = deliveryRouteProvider(id);
    final async = ref.watch(provider);
    final busy = ref.watch(deliveryRouteSubmittingProvider(id));
    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(
        title: Text(seed?.code.isNotEmpty == true ? seed!.code : 'Ruta activa'),
      ),
      body: async.when(
        loading: () => seed == null
            ? const Center(child: CircularProgressIndicator())
            : _body(context, ref, seed, busy),
        error: (e, _) => ConnectionErrorState(
          message: e.toString().replaceFirst('Exception: ', ''),
          onRetry: () => ref.invalidate(provider),
        ),
        data: (route) => _body(context, ref, route, busy),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    DeliveryRoute route,
    bool busy,
  ) {
    final next = route.nextPendingTask;
    return RefreshIndicator(
      onRefresh: () async =>
          ref.refresh(deliveryRouteProvider(route.id).future),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(route),
          const SizedBox(height: 12),
          Text(
            'SECUENCIA DE ACTIVIDADES',
            style: TextStyle(
              color: MyColors.secondyColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (route.tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No hay actividades en esta ruta.',
                textAlign: TextAlign.center,
                style: TextStyle(color: MyColors.secondyColorOpacity),
              ),
            ),
          ...route.tasks.map(
            (task) => _task(context, ref, route, task, next?.id == task.id),
          ),
          if (route.nextAction == null && route.nextPendingTask != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: MyColors.primarycolor),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Completa todas las entregas y retiros antes de iniciar el retorno a bodega.',
                style: TextStyle(
                  color: MyColors.secondyColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () async {
                    final ok = await Navigator.pushNamed(
                      context,
                      'logistics/route/novelty',
                      arguments: route,
                    );
                    if (ok == true) {
                      ref.invalidate(deliveryRouteProvider(route.id));
                    }
                  },
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Reportar novedad general'),
            style: OutlinedButton.styleFrom(
              foregroundColor: MyColors.redColor,
              side: BorderSide(color: MyColors.redColor),
            ),
          ),
          if (route.nextAction != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: busy ? null : () => _event(context, ref, route),
              icon: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.arrow_forward),
              label: Text(route.nextAction!.label),
              style: FilledButton.styleFrom(
                backgroundColor: MyColors.secondyColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _header(DeliveryRoute route) {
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
              Icon(Icons.route_outlined, color: MyColors.secondyColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  route.code.isEmpty ? 'Ruta #${route.id}' : route.code,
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
          if (route.vehicle.isNotEmpty) _line('Vehiculo', route.vehicle),
          _line('Inicio', _date(route.startedAt)),
          _line('Retorno', _date(route.returnStartedAt)),
          const SizedBox(height: 10),
          Text(
            '${route.completedTasks} de $total actividades completadas',
            style: TextStyle(color: MyColors.secondyColorOpacity),
          ),
          if (total > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(
                value: route.completedTasks / total,
                backgroundColor: MyColors.outline,
                color: MyColors.primarycolor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _task(
    BuildContext context,
    WidgetRef ref,
    DeliveryRoute route,
    DeliveryRouteTask task,
    bool next,
  ) {
    final pickup = task.type == DeliveryRouteTaskType.pickup;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () async {
            if (pickup && task.pickup != null) {
              await Navigator.pushNamed(
                context,
                'logistics/pickup/detail',
                arguments: {
                  'pickup_order': task.pickup,
                  'requires_driver_action':
                      !task.isResolved && task.requiresDriverAction,
                },
              );
            } else if (task.ticket != null) {
              await Navigator.pushNamed(
                context,
                'logistics/ticket/detail',
                arguments: {
                  'ticket': LogisticsTicket(
                    id: task.ticket!.id,
                    code: task.ticket!.code,
                  ),
                  'requires_driver_action':
                      !task.isResolved && task.requiresDriverAction,
                },
              );
            }
            ref.invalidate(deliveryRouteProvider(route.id));
          },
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
                      : MyColors.secondyColor,
                  foregroundColor: Colors.white,
                  child: Text('${task.sequence}'),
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
                        pickup ? 'RETIRO' : 'ENTREGA',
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

  Future<void> _event(
    BuildContext context,
    WidgetRef ref,
    DeliveryRoute route,
  ) async {
    final action = route.nextAction;
    if (action == null) return;
    final busy = deliveryRouteSubmittingProvider(route.id);
    ref.read(busy.notifier).state = true;
    try {
      final location = await ref
          .read(logisticsLocationServiceProvider)
          .current();
      await ref
          .read(deliveryRoutesRepositoryProvider)
          .registerEvent(routeId: route.id, action: action, location: location);
      ref.read(deliveryRoutesRefreshProvider.notifier).state++;
      await ref.read(deliveryRouteProvider(route.id).future);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(action.label)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      ref.read(busy.notifier).state = false;
    }
  }

  Widget _line(String label, String value) => value.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  label,
                  style: TextStyle(color: MyColors.secondyColorOpacity),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: MyColors.secondyColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
  String _date(DateTime? value) =>
      value == null ? '' : DateFormat('dd/MM/yyyy HH:mm', 'es').format(value);
}
