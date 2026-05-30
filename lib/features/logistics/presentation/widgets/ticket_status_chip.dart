import 'package:flutter/material.dart';

class TicketStatusChip extends StatelessWidget {
  const TicketStatusChip({
    super.key,
    required this.status,
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.isEmpty ? 'Sin estado' : status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  static Color colorFor(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('entregado') ||
        normalized.contains('complet') ||
        normalized == 'delivered' ||
        normalized == 'loaded' ||
        normalized == 'arrived_back') {
      return Colors.green;
    }
    if (normalized.contains('novedad') ||
        normalized.contains('fall') ||
        normalized == 'delivery_failed' ||
        normalized == 'cancelled') {
      return Colors.red;
    }
    if (normalized.contains('ruta') ||
        normalized.contains('despach') ||
        normalized == 'in_route' ||
        normalized == 'dispatched') {
      return Colors.blue;
    }
    if (normalized.contains('prepar') ||
        normalized.contains('carg') ||
        normalized == 'picking' ||
        normalized == 'loading') {
      return Colors.orange;
    }
    return Colors.grey;
  }
}
