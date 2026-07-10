import 'package:flutter/material.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class TicketActionPanel extends StatelessWidget {
  const TicketActionPanel({
    super.key,
    required this.role,
    required this.status,
    required this.statusCode,
    required this.allowedNextStatuses,
    this.mobileActions = const [],
    required this.onStatusSelected,
    required this.onNoveltySelected,
    this.isBusy = false,
  });

  final String role;
  final String status;
  final String statusCode;
  final List<LogisticsAllowedStatus> allowedNextStatuses;
  final List<String> mobileActions;
  final ValueChanged<String> onStatusSelected;
  final VoidCallback onNoveltySelected;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final actions = _actionsForCurrentState();
    final normalActions = actions.where((a) => !a.isDanger).toList();
    final dangerAction = actions.where((a) => a.isDanger).toList();
    final showNoveltyButton = _canReportNovelty();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (normalActions.isNotEmpty) _buildActionGrid(normalActions),
        if (dangerAction.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final action in dangerAction) _buildDangerButton(action),
        ],
        if (showNoveltyButton) ...[
          const SizedBox(height: 10),
          _buildNoveltyButton(),
        ],
        if (isBusy) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 3),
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
                  style: TextStyle(
                    color: Colors.amber.shade900,
                    fontSize: 11,
                  ),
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
        onPressed: isBusy ? null : () => onStatusSelected(action.value),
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
        onPressed: isBusy ? null : () => onStatusSelected(action.value),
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

  Widget _buildNoveltyButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: isBusy ? null : onNoveltySelected,
        icon: const Icon(Icons.warning_amber_rounded, size: 20, color: Colors.white),
        label: const Text(
          'Reportar novedad del ticket',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC62828),
          disabledBackgroundColor: const Color(0xFFC62828).withOpacity(0.55),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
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
          .where((status) => status.value != 'delivery_failed')
          .map(_TicketAction.fromAllowed)
          .toList();
    }
    if (mobileActions.isNotEmpty) {
      return mobileActions
          .map(_TicketAction.fromMobileAction)
          .whereType<_TicketAction>()
          .where((action) => action.value != 'delivery_failed')
          .toList();
    }
    return _actionsForRole(role);
  }

  bool _canReportNovelty() {
    if (mobileActions.isEmpty) return true;
    return mobileActions.any((action) {
      final normalized = action.toLowerCase();
      return normalized == 'delivery_failed' ||
          normalized == 'report_issue' ||
          normalized == 'report_novelty' ||
          normalized == 'novelty';
    });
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
      status.label,
      status.value,
      _iconFor(status.value),
      _colorFor(status.value),
      isDanger: status.value == 'delivery_failed' || status.value == 'cancelled',
    );
  }

  factory _TicketAction.fromValue(String value) {
    return _TicketAction(
      _labelFor(value),
      value,
      _iconFor(value),
      _colorFor(value),
      isDanger: value == 'delivery_failed' || value == 'cancelled',
    );
  }

  static _TicketAction? fromMobileAction(String action) {
    final status = _statusFromMobileAction(action);
    if (status == null) return null;
    return _TicketAction.fromValue(status);
  }

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDanger;

  static IconData _iconFor(String value) {
    switch (value) {
      case 'in_route':
        return Icons.route_outlined;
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

  static String _labelFor(String value) {
    switch (value) {
      case 'in_route':
        return 'Iniciar ruta';
      case 'delivered':
        return 'Entregar';
      case 'returning':
        return 'Retornar';
      case 'arrived_back':
        return 'Registrar retorno';
      case 'delivery_failed':
        return 'Reportar novedad';
      case 'loading':
        return 'Iniciar carga';
      case 'loaded':
        return 'Marcar cargado';
      case 'dispatched':
        return 'Despachar';
      default:
        return value;
    }
  }

  static String? _statusFromMobileAction(String action) {
    switch (action.toLowerCase()) {
      case 'in_route':
      case 'start_route':
        return 'in_route';
      case 'delivered':
      case 'mark_delivered':
      case 'capture_delivery':
        return 'delivered';
      case 'returning':
      case 'start_return':
        return 'returning';
      case 'arrived_back':
      case 'mark_arrived_back':
        return 'arrived_back';
      case 'loading':
      case 'loaded':
      case 'dispatched':
        return action.toLowerCase();
      default:
        return null;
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
