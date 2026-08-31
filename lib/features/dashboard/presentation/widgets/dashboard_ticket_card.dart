import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_status_chip.dart';

class DashboardTicketCard extends StatelessWidget {
  const DashboardTicketCard({
    super.key,
    required this.ticket,
    this.onTap,
  });

  final DashboardTicketItem ticket;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: MyColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      ticket.code,
                      style: TextStyle(
                        color: MyColors.secondyColorOpacity,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right,
                      color: MyColors.secondyColorOpacity,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ticket.customerName,
                  style: TextStyle(
                    color: MyColors.secondyColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: MyColors.secondyColorOpacity,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        ticket.address,
                        style: TextStyle(
                          color: MyColors.secondyColorOpacity,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.zone,
                  style: TextStyle(
                    color: MyColors.secondyColorOpacity,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TicketStatusChip(status: ticket.status),
                    const Spacer(),
                    Text(
                      '${ticket.productCount} productos',
                      style: TextStyle(
                        color: MyColors.secondyColorOpacity,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
