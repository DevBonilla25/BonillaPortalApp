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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        status.isEmpty ? 'Sin estado' : status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  static Color colorFor(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('entregado') || normalized.contains('complet')) {
      return Colors.green;
    }
    if (normalized.contains('novedad') || normalized.contains('fall')) {
      return Colors.red;
    }
    if (normalized.contains('ruta') || normalized.contains('despach')) {
      return Colors.blue;
    }
    if (normalized.contains('prepar') ||
        normalized.contains('carg')) {
      return Colors.orange;
    }
    return Colors.grey;
  }
}
