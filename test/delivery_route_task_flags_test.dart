import 'package:bonilla_portal/features/logistics/domain/delivery_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('is_resolved prevalece sobre el estado del ticket', () {
    final route = DeliveryRoute.fromJson({
      'id': 1,
      'status': 'in_progress',
      'tasks': [
        {
          'id': 'd1',
          'type': 'delivery',
          'sequence': 1,
          'is_resolved': true,
          'requires_driver_action': false,
          'ticket': {'id': 10, 'status': 'in_route'},
        },
      ],
    });

    final task = route.tasks.single;
    expect(task.isResolved, isTrue);
    expect(task.requiresDriverAction, isFalse);
    expect(route.nextPendingTask, isNull);
    expect(route.completedTasks, 1);
  });

  test('una tarea no resuelta permanece pendiente aunque no tenga accion', () {
    final route = DeliveryRoute.fromJson({
      'id': 1,
      'status': 'in_progress',
      'tasks': [
        {
          'id': 'p1',
          'type': 'pickup',
          'sequence': 1,
          'is_resolved': false,
          'requires_driver_action': false,
          'pickup_order': {'id': 20, 'status': 'assigned'},
        },
      ],
    });

    expect(route.nextPendingTask?.id, 'p1');
    expect(route.tasks.single.requiresDriverAction, isFalse);
  });
}
