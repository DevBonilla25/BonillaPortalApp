import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('contrato de tareas de ruta', () {
    test('ordena delivery y pickup_order por sequence', () {
      final route = DeliveryRoute.fromJson({
        'id': 7,
        'status': 'in_progress',
        'tasks': [
          {
            'id': 'p1',
            'type': 'pickup',
            'sequence': 2,
            'pickup_order': {'id': 20, 'status': 'assigned'},
          },
          {
            'id': 'd1',
            'type': 'delivery',
            'sequence': 1,
            'ticket': {'id': 10, 'status': 'in_route'},
          },
        ],
      });

      expect(route.tasks.map((task) => task.id), ['d1', 'p1']);
      expect(route.tasks.last.pickup?.id, '20');
    });

    test('incorpora tareas presentes en un detalle actualizado', () {
      final refreshed = DeliveryRoute.fromJson({
        'id': 7,
        'status': 'in_progress',
        'tasks': [
          {
            'id': 'd1',
            'type': 'delivery',
            'sequence': 1,
            'ticket': {'id': 10, 'status': 'in_route'},
          },
          {
            'id': 'p1',
            'type': 'pickup',
            'sequence': 2,
            'pickup_order': {'id': 20, 'status': 'assigned'},
          },
        ],
      });

      expect(refreshed.tasks.length, 2);
      expect(refreshed.pickupCount, 1);
    });
  });
}
