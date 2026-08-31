import 'package:bonilla_portal/core/notifications/operational_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reconoce notificacion de pickup_order', () {
    final service = OperationalNotificationService(
      navigatorKey: GlobalKey<NavigatorState>(),
    );

    final payload = service.parsePayload({
      'type': 'pickup_order_assigned',
      'pickup_order_id': '45',
      'pickup_order_code': 'RET-000045',
      'notification_id': '9',
    });

    expect(payload, isNotNull);
    expect(payload!.isPickupOrder, isTrue);
    expect(payload.pickupOrderId, '45');
    expect(payload.pickupOrderCode, 'RET-000045');
    expect(payload.ticketId, isNull);
  });

  test('prioriza retiro cuando el tipo general incluye notificacion', () {
    final service = OperationalNotificationService(
      navigatorKey: GlobalKey<NavigatorState>(),
    );

    final payload = service.parsePayload({
      'type': 'driver_notification',
      'pickupOrderId': 46,
      'pickupCode': 'RET-000046',
    });

    expect(payload?.isPickupOrder, isTrue);
    expect(payload?.pickupOrderId, '46');
  });
}
