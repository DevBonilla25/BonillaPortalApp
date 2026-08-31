import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

class TicketCustomerCard extends StatelessWidget {
  const TicketCustomerCard({
    super.key,
    required this.ticket,
  });

  final LogisticsTicket ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          _buildAddressSection(),
          if (_hasPhone) _buildPhoneRow(context),
          _buildInfoGrid(),
        ],
      ),
    );
  }

  bool get _hasPhone => _phoneNumbers.isNotEmpty;

  List<String> get _phoneNumbers {
    return [
      ticket.customerPhone,
      ticket.customerPhone2,
    ].whereType<String>().map((phone) => phone.trim()).where((phone) => phone.isNotEmpty).toList();
  }

  Widget _buildAddressSection() {
    final hasAddress =
        ticket.address != null && ticket.address!.isNotEmpty;
    final hasReference =
        ticket.reference != null && ticket.reference!.isNotEmpty;

    if (!hasAddress && !hasReference) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: Colors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasAddress)
                  Text(
                    ticket.address!,
                    style: TextStyle(
                      color: MyColors.secondyColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                if (hasReference)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      ticket.reference!,
                      style: TextStyle(
                        color: MyColors.secondyColorOpacity,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final phone in _phoneNumbers)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _openPhoneDialer(context, phone),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.phone_outlined,
                        color: Colors.blue,
                        size: 20,
                      ),
                    ),
                      const SizedBox(width: 12),
                      Text(
                        phone,
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openPhoneDialer(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la aplicacion de llamadas.')),
      );
    }
  }

  Widget _buildInfoGrid() {
    final items = <_InfoItem>[
      if (ticket.zone != null && ticket.zone!.isNotEmpty)
        _InfoItem(Icons.map_outlined, 'Zona', ticket.zone!, Colors.purple),
      if (ticket.observations != null && ticket.observations!.isNotEmpty)
        _InfoItem(
            Icons.notes_outlined, 'Observaciones', ticket.observations!, Colors.amber.shade700),
    ];

    if (items.isEmpty) return const SizedBox(height: 16);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.icon, size: 16, color: item.color),
                const SizedBox(width: 8),
                Text(
                  '${item.label}: ',
                  style: TextStyle(
                    color: MyColors.secondyColorOpacity,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: Text(
                    item.value,
                    style: TextStyle(
                      color: MyColors.secondyColor,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem(this.icon, this.label, this.value, this.color);

  final IconData icon;
  final String label;
  final String value;
  final Color color;
}
