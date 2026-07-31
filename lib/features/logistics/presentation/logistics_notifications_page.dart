import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:bonilla_portal/features/logistics/domain/driver_notification.dart';
import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_notifications_notifier.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_ticket_detail_notifier.dart';

class LogisticsNotificationsPage extends ConsumerStatefulWidget {
  const LogisticsNotificationsPage({super.key});

  @override
  ConsumerState<LogisticsNotificationsPage> createState() =>
      _LogisticsNotificationsPageState();
}

class _LogisticsNotificationsPageState
    extends ConsumerState<LogisticsNotificationsPage>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(logisticsNotificationsProvider.notifier).refresh();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 180) {
      ref.read(logisticsNotificationsProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(logisticsNotificationsProvider);
    final notifier = ref.read(logisticsNotificationsProvider.notifier);

    return Scaffold(
      backgroundColor: MyColors.screenBackground,
      appBar: AppBar(title: const Text('Notificaciones')),
      body: RefreshIndicator(
        onRefresh: notifier.refresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (state.errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(state.errorMessage),
              ),
            if (state.items.isEmpty && !state.isLoading)
              Center(
                child: NoDataWidget(text: 'No tienes notificaciones'),
              ),
            for (final notification in state.items)
              _NotificationTile(
                notification: notification,
                onTap: () => _openNotification(notification, notifier),
              ),
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNotification(
    DriverNotification notification,
    LogisticsNotificationsNotifier notifier,
  ) async {
    try {
      await notifier.markRead(notification);
    } catch (_) {}

    final ticketId = notification.ticketId;
    if (ticketId == null || ticketId.isEmpty || !mounted) return;
    final cache = ref.read(logisticsTicketDetailCacheProvider);
    final updatedCache = Map<String, LogisticsTicket>.from(cache)..remove(ticketId);
    ref.read(logisticsTicketDetailCacheProvider.notifier).state = updatedCache;
    ref.invalidate(
      logisticsTicketDetailProvider(
        LogisticsTicketDetailArgs(
          ticketId: ticketId,
          seed: LogisticsTicket(id: ticketId, code: notification.ticketCode),
        ),
      ),
    );

    await Navigator.pushNamed(
      context,
      'logistics/ticket/detail',
      arguments: LogisticsTicket(
        id: ticketId,
        code: notification.ticketCode,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final DriverNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = notification.createdAt;
    final dateText =
        date == null ? '' : DateFormat('dd/MM HH:mm').format(date.toLocal());

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: ListTile(
            onTap: onTap,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: notification.isRead
                  ? Colors.grey.shade200
                  : MyColors.primarycolor.withOpacity(0.16),
              child: Icon(
                notification.isRead
                    ? Icons.notifications_none
                    : Icons.notifications_active_outlined,
                color: notification.isRead
                    ? MyColors.secondyColorOpacity
                    : MyColors.primarycolorDark,
              ),
            ),
            title: Text(
              notification.title ?? 'Notificacion',
              style: TextStyle(
                color: MyColors.secondyColor,
                fontWeight:
                    notification.isRead ? FontWeight.w600 : FontWeight.w800,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((notification.body ?? '').isNotEmpty)
                    Text(
                      notification.body!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if ((notification.ticketCode ?? '').isNotEmpty)
                        Expanded(
                          child: Text(
                            notification.ticketCode!,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if ((notification.ticketCode ?? '').isNotEmpty &&
                          dateText.isNotEmpty)
                        const SizedBox(width: 8),
                      if (dateText.isNotEmpty)
                        SizedBox(
                          //  width: 90,
                          child: Text(
                            dateText,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: MyColors.secondyColorOpacity,
                              //fontSize: 12,
                            ),
                            //overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!notification.isRead)
          Positioned(
            right: 18,
            top: 18,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: MyColors.primarycolor,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
