import 'package:flutter_test/flutter_test.dart';

import 'package:bonilla_portal/features/logistics/domain/delivery_confirmation.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';

void main() {

  group('nuevo flujo de entrega', () {
    for (final status in const [
      'dispatched',
      'in_route',
      'at_destination',
      'unloading',
      'delivered',
      'returning',
      'arrived_back',
      'pending_reassignment',
      'cancelled',
      'future_backend_status',
    ]) {
      test('acepta el estado $status sin romper el modelo', () {
        final ticket = LogisticsTicket.fromJson({
          'id': 1,
          'status': status,
          'status_label': 'Estado',
          'mobile_bucket': 'in_route',
          'allowed_next_statuses': const [],
        });

        expect(ticket.status, status);
        expect(ticket.displayStatus, 'Estado');
      });
    }

    test('interpreta acciones permitidas y marcas de tiempo nuevas', () {
      final ticket = LogisticsTicket.fromJson({
        'status': 'at_destination',
        'allowed_next_statuses': [
          {'value': 'unloading', 'label': 'Descargando'},
        ],
        'arrived_destination_at': '2026-07-31T15:30:00Z',
        'unloading_at': '2026-07-31T16:00:00Z',
      });

      expect(ticket.allowedNextStatuses.single.value, 'unloading');
      expect(ticket.arrivedDestinationAt, isNotNull);
      expect(ticket.unloadingAt, isNotNull);
    });

    test('conserva productos que retornan en una entrega fallida', () {
      const confirmation = DeliveryConfirmation(
        ticketId: '10',
        type: 'failed_delivery',
        goodsRemainOnVehicle: true,
        returnItems: [
          DeliveryReturnItem(ticketItemId: '20', quantity: 2),
        ],
      );

      expect(confirmation.goodsRemainOnVehicle, isTrue);
      expect(confirmation.returnItems.single.ticketItemId, '20');
      expect(confirmation.returnItems.single.quantity, 2);
    });

  });
}



