import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/widgets/ticket_action_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('no muestra inicio individual de ruta', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TicketActionPanel(
            role: 'driver',
            status: 'Despachado',
            statusCode: 'dispatched',
            allowedNextStatuses: const [
              LogisticsAllowedStatus(value: 'in_route', label: 'Iniciar ruta'),
            ],
            onStatusSelected: (_) {},
            onNoveltySelected: () {},
            onFailedDeliverySelected: () {},
          ),
        ),
      ),
    );

    expect(find.text('Iniciar ruta'), findsNothing);
    expect(find.text('Iniciar entrega'), findsNothing);
  });
}
