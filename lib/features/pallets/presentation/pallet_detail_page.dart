import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_list_notifier.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/pallet_transfer_history_page.dart';

/// Resumen del pallet antes de abrir el historial de transferencias.
class PalletDetailPage extends StatelessWidget {
  const PalletDetailPage({super.key, required this.pallet});

  final Pallet pallet;

  @override
  Widget build(BuildContext context) {
    final status = pallet.descEstado ?? '';
    final statusColor = PalletsListNotifier.colorForStatus(status);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pallet.descripcion?.trim().isNotEmpty == true
              ? pallet.descripcion!
              : 'Detalle del pallet',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Image.asset(
              'assets/img/pallet.png',
              width: 72,
              height: 72,
            ),
          ),
          const SizedBox(height: 20),
          _InfoRow(label: 'Descripción', value: pallet.descripcion ?? '—'),
          _InfoRow(label: 'Observaciones', value: pallet.observaciones ?? '—'),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Estado',
                style: TextStyle(
                  color: MyColors.secondyColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  status.isEmpty ? '—' : status,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Fecha creación',
            value: _formatDate(pallet.fechaCreacion),
          ),
          if ((pallet.applicationUserName ?? '').isNotEmpty)
            _InfoRow(label: 'Usuario', value: pallet.applicationUserName!),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => PalletTransferHistoryPage(pallet: pallet),
                  ),
                );
              },
              icon: const Icon(Icons.history),
              label: const Text('Ver historial de transferencias'),
              style: FilledButton.styleFrom(
                backgroundColor: MyColors.secondyColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return '—';
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: MyColors.secondyColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xff78828a),
            ),
          ),
        ],
      ),
    );
  }
}
