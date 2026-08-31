import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/connection_error_state.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_ticket_detail_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_action_panel.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_customer_card.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_guide_preview.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_products_list.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_status_chip.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_timeline.dart';

class LogisticsTicketDetailPage extends ConsumerWidget {
  const LogisticsTicketDetailPage({super.key, this.seed});

  final LogisticsTicket? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeSeed = _seedFromRoute(context) ?? seed;
    final allowsRouteAction = _routeTaskAllowsAction(context);
    final ticketId = routeSeed?.id ?? '';
    final provider = logisticsTicketDetailProvider(
      LogisticsTicketDetailArgs(ticketId: ticketId, seed: routeSeed),
    );
    final ticketAsync = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final isSubmitting = ref.watch(
      logisticsTicketStatusSubmittingProvider(ticketId),
    );
    final isActionLocked = ref.watch(
      logisticsTicketActionLockedProvider(ticketId),
    );
    final title =
        ticketAsync.valueOrNull?.code ?? routeSeed?.code ?? 'Detalle de ticket';

    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(title: Text(title), elevation: 0),
      body: ticketAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ConnectionErrorState(
          message:
              'Busca un lugar con mejor cobertura o activa tus datos moviles para volver a cargar el ticket.',
          onRetry: () => ref.invalidate(provider),
        ),
        data: (ticket) {
          if (ticket == null) {
            return const Center(child: Text('No se pudo cargar el ticket.'));
          }
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              _HeaderCard(ticket: ticket),
              const SizedBox(height: 12),
              TicketCustomerCard(ticket: ticket),
              const SizedBox(height: 12),
              _SectionHeader(
                title: 'PRODUCTOS',
                icon: Icons.inventory_2_outlined,
              ),
              const SizedBox(height: 6),
              TicketProductsList(products: ticket.products),
              const SizedBox(height: 12),
              _SectionHeader(title: 'GUÍA', icon: Icons.image_outlined),
              const SizedBox(height: 6),
              TicketGuidePreview(imageUrl: ticket.guideImageUrl),
              if (allowsRouteAction) ...[
                const SizedBox(height: 12),
                _SectionHeader(
                  title: 'CAMBIAR ESTADO',
                  icon: Icons.swap_horiz_outlined,
                ),
                const SizedBox(height: 6),
                TicketActionPanel(
                  role: ticket.assignedRole ?? '',
                  status: ticket.displayStatus,
                  statusCode: ticket.status ?? '',
                  allowedNextStatuses: ticket.allowedNextStatuses,
                  isBusy: isSubmitting,
                  isLocked: isActionLocked,
                  onStatusSelected: (status) async {
                    if (status == 'delivered') {
                      final updated = await _openEvidenceForm(
                        context: context,
                        notifier: notifier,
                        ticket: ticket,
                        type: 'delivery',
                      );
                      if (updated && context.mounted) {
                        _lockActions(context, ticketId);
                        await _showDeliveryCompletion(
                          context: context,
                          ref: ref,
                          deliveredTicketId: ticketId,
                        );
                      }
                      return;
                    }
                    try {
                      final ok = await notifier.changeStatus(status);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Estado actualizado correctamente.'
                                : 'No se pudo actualizar el estado.',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(_friendlyError(e))),
                      );
                    } finally {
                      _lockActions(context, ticketId);
                    }
                  },
                  onNoveltySelected: () async {
                    final updated = await _openEvidenceForm(
                      context: context,
                      notifier: notifier,
                      ticket: ticket,
                      type: 'novelty',
                    );
                    if (updated) _lockActions(context, ticketId);
                  },
                  onFailedDeliverySelected: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Confirmar entrega no realizada'),
                        content: const Text(
                          'El ticket se enviara a retorno y la mercaderia debera regresar a bodega.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Cancelar'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: const Text('Continuar'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true || !context.mounted) return;
                    final updated = await _openEvidenceForm(
                      context: context,
                      notifier: notifier,
                      ticket: ticket,
                      type: 'failed_delivery',
                    );
                    if (updated && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ticket enviado a retorno'),
                        ),
                      );
                      Navigator.pop(context, true);
                    }
                  },
                ),
              ],
              const SizedBox(height: 12),
              _SectionHeader(title: 'TIMELINE', icon: Icons.timeline_outlined),
              const SizedBox(height: 6),
              TicketTimeline(events: ticket.events),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    if (message.contains('403')) {
      return 'No tienes permiso para realizar esta accion.';
    }
    return message.isEmpty ? 'No se pudo actualizar el estado.' : message;
  }

  void _lockActions(BuildContext context, String ticketId) {
    if (ticketId.isEmpty) return;
    final lockProvider = logisticsTicketActionLockedProvider(ticketId);
    final container = ProviderScope.containerOf(context, listen: false);
    if (container.read(lockProvider)) return;
    container.read(lockProvider.notifier).state = true;
    Future<void>.delayed(const Duration(seconds: 10), () {
      container.read(lockProvider.notifier).state = false;
    });
  }

  Future<bool> _openEvidenceForm({
    required BuildContext context,
    required LogisticsTicketDetailNotifier notifier,
    required LogisticsTicket ticket,
    required String type,
  }) async {
    final updated = await Navigator.pushNamed(
      context,
      'logistics/ticket/evidence',
      arguments: {'ticket': ticket, 'type': type},
    );
    if (updated is LogisticsTicket) {
      notifier.setTicket(updated);
      if (!context.mounted) return true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            type == 'novelty'
                ? 'Novedad registrada.'
                : type == 'failed_delivery'
                ? 'Ticket enviado a retorno.'
                : 'Evidencia de entrega guardada.',
          ),
        ),
      );
      return true;
    }
    return false;
  }

  Future<void> _showDeliveryCompletion({
    required BuildContext context,
    required WidgetRef ref,
    required String deliveredTicketId,
  }) async {
    List<LogisticsTicket> activeTickets = const [];
    try {
      final user = await ref.read(logisticsSessionUserProvider.future);
      activeTickets = await ref
          .read(logisticsRepositoryProvider)
          .getAssignedTickets(
            userId: user.id ?? '',
            role: user.rol ?? '',
            scope: 'active',
          );
      activeTickets = activeTickets
          .where(
            (ticket) =>
                ticket.id != deliveredTicketId &&
                !const {'delivered', 'cancelled'}.contains(ticket.status),
          )
          .toList();
    } catch (_) {
      // La lista puede recargarse al volver; la entrega ya fue confirmada.
    }
    if (!context.mounted) return;

    final nextTicket = activeTickets.isEmpty ? null : activeTickets.first;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Entrega confirmada'),
        content: Text(
          nextTicket == null
              ? 'No quedan tickets activos.'
              : 'La evidencia se guardo correctamente.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context, true);
            },
            child: const Text('Volver a mis tickets'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              if (nextTicket == null) {
                Navigator.pop(context, true);
                return;
              }
              Navigator.pushReplacementNamed(
                context,
                'logistics/ticket/detail',
                arguments: nextTicket,
              );
            },
            child: Text(
              nextTicket == null ? 'Ver resumen' : 'Siguiente ticket',
            ),
          ),
        ],
      ),
    );
  }

  LogisticsTicket? _seedFromRoute(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is LogisticsTicket) return args;
    if (args is Map && args['ticket'] is LogisticsTicket) {
      return args['ticket'] as LogisticsTicket;
    }
    if (args is Map) {
      return LogisticsTicket.fromJson(Map<String, dynamic>.from(args));
    }
    return null;
  }

  bool _routeTaskAllowsAction(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['requires_driver_action'] is bool) {
      return args['requires_driver_action'] as bool;
    }
    return true;
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.ticket});

  final LogisticsTicket ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /*
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: MyColors.secondyColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person_outlined,
                  color: MyColors.secondyColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              */
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.customerName ?? 'Cliente sin nombre',
                      style: TextStyle(
                        color: MyColors.secondyColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: MyColors.secondyColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.person_outlined,
                              color: MyColors.secondyColor,
                              size: 22,
                            ),
                          ),
                          if (ticket.code != null)
                            Text(
                              ticket.code!,
                              style: TextStyle(
                                color: MyColors.secondyColorOpacity,
                                fontSize: 13,
                              ),
                            ),
                          TicketStatusChip(status: ticket.displayStatus),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              _MetaTag(
                icon: Icons.flag_outlined,
                label: ticket.priority ?? 'Sin prioridad',
                color: _priorityColor(ticket.priority),
              ),
              const SizedBox(width: 10),
              _MetaTag(
                icon: Icons.badge_outlined,
                label: ticket.assignedRole ?? 'Rol no definido',
                color: MyColors.secondyColor,
              ),
              const SizedBox(width: 10),
              _MetaTag(
                icon: Icons.inventory_2_outlined,
                label:
                    '${ticket.itemsCount > 0 ? ticket.itemsCount : ticket.products.length} prod.',
                color: Colors.teal,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _priorityColor(String? priority) {
    final p = (priority ?? '').toLowerCase();
    if (p.contains('alta') || p.contains('urgent')) return Colors.red;
    if (p.contains('media') || p.contains('normal')) return Colors.orange;
    return Colors.blueGrey;
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: MyColors.secondyColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: MyColors.secondyColor,
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
