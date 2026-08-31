import 'package:flutter/material.dart';

class PendingSyncBanner extends StatelessWidget {
  const PendingSyncBanner({
    super.key,
    required this.pendingCount,
  });

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    if (pendingCount <= 0) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.amber.shade100,
      child: Text(
        '$pendingCount evento(s) pendiente(s) por sincronizar',
        style: TextStyle(
          color: Colors.amber.shade900,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
