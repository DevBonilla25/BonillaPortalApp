import 'package:bonilla_portal/core/notifications/operational_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parsePayload accepts dispatched ticket payload', () {
    final service = OperationalNotificationService(
      navigatorKey: GlobalKey<NavigatorState>(),
    );

    final payload = service.parsePayload({
      'type': 'ticket_dispatched',
      'ticket_id': '123',
      'ticket_code': 'TCK-000123',
      'title': 'Ticket despachado',
      'body': 'El ticket TCK-000123 esta listo para entrega.',
    });

    expect(payload, isNotNull);
    expect(payload!.ticketId, '123');
    expect(payload.ticketCode, 'TCK-000123');
    expect(payload.type, 'ticket_dispatched');
  });

  test('parsePayload ignores unrelated payloads', () {
    final service = OperationalNotificationService(
      navigatorKey: GlobalKey<NavigatorState>(),
    );

    final payload = service.parsePayload({
      'type': 'marketing',
      'ticket_id': '123',
    });

    expect(payload, isNull);
  });
}
