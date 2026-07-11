import 'dart:convert';

import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_notifications_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_ticket_detail_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OperationalNotificationService {
  OperationalNotificationService({
    required GlobalKey<NavigatorState> navigatorKey,
  }) : _navigatorKey = navigatorKey;

  final GlobalKey<NavigatorState> _navigatorKey;

  static const ticketDetailRoute = 'logistics/ticket/detail';

  OperationalNotificationPayload? parsePayload(Map<String, dynamic> data) {
    final type = data['type']?.toString().toLowerCase().trim();
    final ticketId = _firstText(data, const [
      'ticket_id',
      'ticketId',
      'id',
    ]);
    final ticketCode = _firstText(data, const [
      'ticket_code',
      'ticketCode',
      'code',
    ]);

    if (ticketId == null && ticketCode == null) return null;

    final isTicketEvent = type == null ||
        type.isEmpty ||
        type.startsWith('ticket_') ||
        type == 'ticket.dispatched' ||
        type == 'ticket.assigned' ||
        type.contains('notification');
    final isSupportedStatus = type == null ||
        type.isEmpty ||
        type.contains('assigned') ||
        type.contains('asignment') ||
        type.contains('assignment') ||
        type.contains('dispatched') ||
        type.contains('notification');
    if (!isTicketEvent || !isSupportedStatus) return null;

    return OperationalNotificationPayload(
      notificationId: _firstText(data, const [
        'notification_id',
        'notificationId',
        'driver_notification_id',
      ]),
      type: type ?? '',
      ticketId: ticketId,
      ticketCode: ticketCode,
      title: data['title']?.toString(),
      body: data['body']?.toString(),
      rawData: data,
    );
  }

  String? encodePayload(Map<String, dynamic> data) {
    final payload = parsePayload(data);
    if (payload == null) return null;
    return jsonEncode(payload.rawData);
  }

  Future<void> handleRemoteData(Map<String, dynamic> data) async {
    final payload = parsePayload(data);
    if (payload == null) return;
    await markNotificationRead(payload);
    refreshTicket(payload);
    await openTicket(payload);
  }

  void refreshTicketFromData(Map<String, dynamic> data) {
    final payload = parsePayload(data);
    if (payload == null) return;
    refreshTicket(payload);
  }

  Future<void> handleLocalNotificationPayload(String? payload) async {
    if (payload == null || payload.isEmpty) return;
    final dynamic decoded;
    try {
      decoded = jsonDecode(payload);
    } on FormatException {
      return;
    }
    if (decoded is! Map) return;
    await handleRemoteData(Map<String, dynamic>.from(decoded));
  }

  Future<void> openTicket(OperationalNotificationPayload payload) async {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    final ticket = LogisticsTicket(
      id: payload.ticketId,
      code: payload.ticketCode,
    );
    await navigator.pushNamed(ticketDetailRoute, arguments: ticket);
  }

  void refreshTicket(OperationalNotificationPayload payload) {
    final ticketId = payload.ticketId;
    final context = _navigatorKey.currentContext;
    if (ticketId == null || ticketId.isEmpty || context == null) return;

    final container = ProviderScope.containerOf(context, listen: false);
    final cache = container.read(logisticsTicketDetailCacheProvider);
    if (cache.containsKey(ticketId)) {
      container.read(logisticsTicketDetailCacheProvider.notifier).state = {
        for (final entry in cache.entries)
          if (entry.key != ticketId) entry.key: entry.value,
      };
    }
    container.invalidate(
      logisticsTicketDetailProvider(
        LogisticsTicketDetailArgs(
          ticketId: ticketId,
          seed: LogisticsTicket(
            id: payload.ticketId,
            code: payload.ticketCode,
          ),
        ),
      ),
    );
    container.read(logisticsTicketsRefreshSignalProvider.notifier).state++;
    container.read(logisticsNotificationsRefreshSignalProvider.notifier).state++;
  }

  Future<void> markNotificationRead(
    OperationalNotificationPayload payload,
  ) async {
    final notificationId = payload.notificationId;
    final context = _navigatorKey.currentContext;
    if (notificationId == null || notificationId.isEmpty || context == null) {
      return;
    }

    try {
      final container = ProviderScope.containerOf(context, listen: false);
      await container
          .read(logisticsRepositoryProvider)
          .markNotificationRead(notificationId);
    } catch (_) {}
  }

  String? _firstText(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}

class OperationalNotificationPayload {
  const OperationalNotificationPayload({
    this.notificationId,
    required this.type,
    required this.rawData,
    this.ticketId,
    this.ticketCode,
    this.title,
    this.body,
  });

  final String? notificationId;
  final String type;
  final String? ticketId;
  final String? ticketCode;
  final String? title;
  final String? body;
  final Map<String, dynamic> rawData;
}
