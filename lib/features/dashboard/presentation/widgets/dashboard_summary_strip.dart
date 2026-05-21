import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';

/// Franja superior con totales por estado.
class DashboardSummaryStrip extends StatelessWidget {
  const DashboardSummaryStrip({
    super.key,
    required this.summary,
  });

  final DashboardTicketSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: MyColors.secondyColor,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 36),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCard(value: '${summary.asignados}', label: 'Asignados'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(value: '${summary.enRuta}', label: 'En ruta'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(value: '${summary.entregados}', label: 'Entregados'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              value: '${summary.pendienteSync}',
              label: 'Pend. sync',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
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
    );
  }
}
