import 'package:bonilla_portal/features/dashboard/domain/dashboard_ticket_item.dart';
import 'package:bonilla_portal/features/dashboard/presentation/widgets/dashboard_summary_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('selecciona la sección tocada', (tester) async {
    var selected = DashboardSection.assigned;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardSummaryStrip(
            summary: const DashboardTicketSummary(
              asignados: 2,
              enRuta: 3,
              retiros: 1,
              novedades: 4,
            ),
            selected: selected,
            onSelected: (value) => selected = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Retiros'));

    expect(selected, DashboardSection.pickups);
  });
}
