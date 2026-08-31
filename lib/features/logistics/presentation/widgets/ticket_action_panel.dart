import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:flutter/material.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class TicketActionPanel extends StatelessWidget {
  const TicketActionPanel({
    super.key,
    required this.role,
    required this.status,
    required this.statusCode,
    required this.allowedNextStatuses,
    required this.onStatusSelected,
    required this.onNoveltySelected,
    required this.onFailedDeliverySelected,
    this.isBusy = false,
    this.isLocked = false,
  });

  final String role;
  final String status;
  final String statusCode;
  final List<LogisticsAllowedStatus> allowedNextStatuses;
  final ValueChanged<String> onStatusSelected;
  final VoidCallback onNoveltySelected;
  final VoidCallback onFailedDeliverySelected;
  final bool isBusy;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final showNoveltyButton = _canReportNovelty();
    final showDeliveryEvidenceButton = statusCode == 'unloading';
    final showFailedDeliveryButton =
        statusCode == 'at_destination' || statusCode == 'unloading';
    final actions = [
      ..._actionsForCurrentState(),
      if (showDeliveryEvidenceButton)
        const _TicketAction(
          'Confirmar entrega',
          'delivered',
          Icons.task_alt_outlined,
          Color(0xFF2E7D32),
        ),
    ];
    final normalActions = actions.where((a) => !a.isDanger).toList();
    final dangerAction = actions.where((a) => a.isDanger).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (normalActions.isNotEmpty) _buildActionGrid(normalActions),
        if (dangerAction.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final action in dangerAction) _buildDangerButton(action),
        ],
        if (showFailedDeliveryButton) ...[
          const SizedBox(height: 10),
          _buildFailedDeliveryButton(),
        ],
        if (showNoveltyButton) ...[
          const SizedBox(height: 10),
          _buildNoveltyButton(),
        ],
        if (isBusy) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 3),
        ],
        if (isLocked && !isBusy) ...[
          const SizedBox(height: 10),
          _buildLockedMessage(),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.amber.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 14, color: Colors.amber.shade800),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Estado actual: ${status.isEmpty ? 'Sin estado' : status}.',
                  style: TextStyle(color: Colors.amber.shade900, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionGrid(List<_TicketAction> actions) {
    final rows = <Widget>[];
    for (var i = 0; i < actions.length; i += 2) {
      final first = actions[i];
      final second = i + 1 < actions.length ? actions[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: second != null || i + 1 < actions.length ? 10 : 0,
          ),
          child: Row(
            children: [
              Expanded(child: _buildActionButton(first)),
              const SizedBox(width: 10),
              Expanded(
                child: second != null
                    ? _buildActionButton(second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildActionButton(_TicketAction action) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: isBusy || isLocked
            ? null
            : () {
                if (action.value == 'failed_delivery') {
                  onFailedDeliverySelected();
                  return;
                }
                onStatusSelected(action.value);
              },
        icon: Icon(action.icon, size: 18, color: Colors.white),
        label: Text(
          action.label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: action.color,
          disabledBackgroundColor: action.color.withOpacity(0.55),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      ),
    );
  }

  Widget _buildDangerButton(_TicketAction action) {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: isBusy || isLocked
            ? null
            : () {
                if (action.value == 'failed_delivery') {
                  onFailedDeliverySelected();
                  return;
                }
                onStatusSelected(action.value);
              },
        icon: Icon(action.icon, size: 20, color: Colors.white),
        label: Text(
          action.label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: action.color,
          disabledBackgroundColor: action.color.withOpacity(0.55),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildFailedDeliveryButton() {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: isBusy || isLocked ? null : onFailedDeliverySelected,
        icon: Icon(
          Icons.assignment_return_outlined,
          color: isBusy || isLocked ? const Color(0xFF8A8F98) : Colors.white,
        ),
        label: Text(
          'No se pudo entregar',
          style: TextStyle(
            color: isBusy || isLocked ? const Color(0xFF8A8F98) : Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: MyColors.redColor,
          disabledBackgroundColor: const Color(0xFFE9ECEF),
          foregroundColor: Colors.white,
          disabledForegroundColor: const Color(0xFF8A8F98),
          side: BorderSide(
            color: isBusy || isLocked
                ? const Color(0xFFD0D5DD)
                : MyColors.redColor,
          ),
        ),
      ),
    );
  }

  Widget _buildNoveltyButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: isBusy || isLocked ? null : onNoveltySelected,
        icon: Icon(
          Icons.warning_amber_rounded,
          size: 20,
          color: isBusy || isLocked
              ? const Color(0xFF8A8F98)
              : MyColors.redColor,
        ),
        label: Text(
          'Reportar novedad del ticket',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isBusy || isLocked
                ? const Color(0xFF8A8F98)
                : MyColors.redColor,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: const Color(0xFFE9ECEF),
          disabledForegroundColor: const Color(0xFF8A8F98),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isBusy || isLocked
                  ? const Color(0xFFD0D5DD)
                  : MyColors.redColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockedMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_clock_outlined,
            size: 14,
            color: Colors.blueGrey.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Accion procesada. Espera un momento antes de volver a cambiar el estado.',
              style: TextStyle(color: Colors.blueGrey.shade800, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  List<_TicketAction> _actionsForRole(String role) {
    final byStatus = _actionsForStatus(statusCode);
    if (byStatus.isNotEmpty) return byStatus;

    final byDisplayStatus = _actionsForStatus(status);
    if (byDisplayStatus.isNotEmpty) return byDisplayStatus;

    return _defaultActionsForRole(role);
  }

  List<_TicketAction> _actionsForCurrentState() {
    if (allowedNextStatuses.isNotEmpty) {
      return allowedNextStatuses
          .where(
            (status) =>
                status.value != 'delivery_failed' &&
                status.value != 'cancelled' &&
                status.value != 'delivered' &&
                status.value != 'in_route',
          )
          .map(_TicketAction.fromAllowed)
          .toList();
    }
    return _actionsForRole(role);
  }

  bool _canReportNovelty() {
    return !const {
      'delivered',
      'arrived_back',
      'pending_reassignment',
      'cancelled',
    }.contains(statusCode);
  }

  List<_TicketAction> _actionsForStatus(String value) {
    switch (value.toLowerCase()) {
      case 'created':
      case 'sent_to_warehouse':
        return const [];
      case 'assigned_to_warehouse':
      case 'picking':
        return const [
          _TicketAction(
            'Iniciar carga',
            'loading',
            Icons.inventory_2_outlined,
            Color(0xFF1565C0),
          ),
        ];
      case 'loading':
        return const [
          _TicketAction(
            'Marcar cargado',
            'loaded',
            Icons.task_alt_outlined,
            Color(0xFF00796B),
          ),
        ];
      case 'loaded':
      case 'dispatched':
      case 'in_route':
      case 'at_destination':
      case 'unloading':
      case 'delivered':
      case 'delivery_failed':
      case 'returning':
      case 'arrived_back':
      case 'cancelled':
        return const [];
      default:
        return const [];
    }
  }

  List<_TicketAction> _defaultActionsForRole(String role) {
    final normalized = role.toLowerCase();
    if (normalized.contains('chofer') ||
        normalized.contains('driver') ||
        normalized.contains('auxiliar')) {
      return const [];
    }

    return const [];
  }
}

class _TicketAction {
  const _TicketAction(
    this.label,
    this.value,
    this.icon,
    this.color, {
    this.isDanger = false,
  });

  factory _TicketAction.fromAllowed(LogisticsAllowedStatus status) {
    return _TicketAction(
      _labelFor(status),
      status.value,
      _iconFor(status.value),
      _colorFor(status.value),
      isDanger:
          status.value == 'delivery_failed' || status.value == 'cancelled',
    );
  }

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDanger;

  static String _labelFor(LogisticsAllowedStatus status) {
    switch (status.value) {
      case 'in_route':
        return 'Iniciar entrega';
      case 'at_destination':
        return 'Llegue al destino';
      case 'unloading':
        return 'Iniciar descarga';
      case 'delivered':
        return 'Confirmar entrega';
      default:
        return status.label;
    }
  }

  static IconData _iconFor(String value) {
    switch (value) {
      case 'in_route':
        return Icons.route_outlined;
      case 'at_destination':
        return Icons.location_on_outlined;
      case 'unloading':
        return Icons.move_to_inbox_outlined;
      case 'delivered':
        return Icons.task_alt_outlined;
      case 'returning':
        return Icons.keyboard_return_outlined;
      case 'arrived_back':
        return Icons.flag_outlined;
      case 'delivery_failed':
      case 'cancelled':
        return Icons.warning_amber_rounded;
      case 'loading':
      case 'loaded':
        return Icons.inventory_2_outlined;
      case 'dispatched':
        return Icons.local_shipping_outlined;
      default:
        return Icons.swap_horiz_outlined;
    }
  }

  static Color _colorFor(String value) {
    switch (value) {
      case 'delivered':
      case 'loaded':
      case 'arrived_back':
        return const Color(0xFF2E7D32);
      case 'delivery_failed':
      case 'cancelled':
        return const Color(0xFFC62828);
      case 'in_route':
      case 'loading':
        return const Color(0xFF1565C0);
      case 'returning':
        return const Color(0xFF071E4A);
      default:
        return const Color(0xFFE88A1A);
    }
  }
}
