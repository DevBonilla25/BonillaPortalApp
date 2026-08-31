import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';

enum DashboardSection { assigned, route, pickups, novelties }

class DashboardSummaryStrip extends StatelessWidget {
  const DashboardSummaryStrip({
    super.key,
    required this.summary,
    required this.selected,
    required this.onSelected,
  });

  final DashboardTicketSummary summary;
  final DashboardSection selected;
  final ValueChanged<DashboardSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = [
      (DashboardSection.assigned, summary.asignados, 'Asignados'),
      (DashboardSection.route, summary.enRuta, 'En ruta'),
      (DashboardSection.pickups, summary.retiros, 'Retiros'),
      (DashboardSection.novelties, summary.novedades, 'Novedades'),
    ];
    return Container(
      width: double.infinity,
      color: MyColors.secondyColor,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 36),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(
              child: _SummaryCard(
                value: '${items[index].$2}',
                label: items[index].$3,
                selected: selected == items[index].$1,
                onTap: () => onSelected(items[index].$1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String value;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label: $value',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: selected ? 0.24 : 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? MyColors.primarycolor
                    : Colors.white.withValues(alpha: 0.2),
                width: selected ? 2 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: MyColors.primarycolor.withValues(alpha: 0.24),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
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
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
