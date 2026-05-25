import 'package:flutter/material.dart';

class TicketActionPanel extends StatelessWidget {
  const TicketActionPanel({
    super.key,
    required this.role,
    required this.status,
  });

  final String role;
  final String status;

  @override
  Widget build(BuildContext context) {
    final actions = _actionsForRole(role);
    final normalActions = actions.where((a) => !a.isDanger).toList();
    final dangerAction = actions.where((a) => a.isDanger).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildActionGrid(normalActions),
        if (dangerAction.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final action in dangerAction) _buildDangerButton(action),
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
                  'Estado actual: ${status.isEmpty ? 'Sin estado' : status}. '
                  'Las acciones se conectarán al API en Fase 3.',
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
    for (int i = 0; i < actions.length; i += 2) {
      final first = actions[i];
      final second = i + 1 < actions.length ? actions[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: second != null || i + 1 < actions.length ? 10 : 0),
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
        onPressed: null,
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
          disabledBackgroundColor: action.color,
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
        onPressed: null,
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
          disabledBackgroundColor: action.color,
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
    final normalized = role.toLowerCase();
    if (normalized.contains('chofer') || normalized.contains('driver')) {
      return const [
        _TicketAction('Iniciar carga', Icons.inventory_2_outlined, Color(0xFFE88A1A)),
        _TicketAction('Despachado', Icons.local_shipping_outlined, Color(0xFFD32F2F)),
        _TicketAction('En ruta', Icons.route_outlined, Color(0xFF1565C0)),
        _TicketAction('Entregado', Icons.task_alt_outlined, Color(0xFF2E7D32)),
        _TicketAction('En retorno', Icons.keyboard_return_outlined, Color(0xFF071E4A)),
        _TicketAction('Llegada a bodega', Icons.flag_outlined, Color(0xFF00796B)),
        _TicketAction('Reportar novedad', Icons.warning_amber_rounded, Color(0xFFC62828), isDanger: true),
      ];
    }

    return const [
      _TicketAction('Preparación iniciada', Icons.play_circle_outline, Color(0xFFE88A1A)),
      _TicketAction('Productos preparados', Icons.fact_check_outlined, Color(0xFF2E7D32)),
      _TicketAction('Carga iniciada', Icons.inventory_2_outlined, Color(0xFF1565C0)),
      _TicketAction('Carga completada', Icons.task_alt_outlined, Color(0xFF00796B)),
      _TicketAction('Reportar novedad', Icons.warning_amber_rounded, Color(0xFFC62828), isDanger: true),
    ];
  }
}

class _TicketAction {
  const _TicketAction(this.label, this.icon, this.color, {this.isDanger = false});

  final String label;
  final IconData icon;
  final Color color;
  final bool isDanger;
}
