import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/logistics/domain/driver_notification.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class LogisticsNotificationsState {
  const LogisticsNotificationsState({
    this.items = const [],
    this.isLoading = false,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.errorMessage = '',
  });

  final List<DriverNotification> items;
  final bool isLoading;
  final bool hasMoreData;
  final int currentPage;
  final String errorMessage;

  LogisticsNotificationsState copyWith({
    List<DriverNotification>? items,
    bool? isLoading,
    bool? hasMoreData,
    int? currentPage,
    String? errorMessage,
  }) {
    return LogisticsNotificationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class LogisticsNotificationsNotifier
    extends Notifier<LogisticsNotificationsState> {
  static const _pageSize = 10;

  @override
  LogisticsNotificationsState build() {
    ref.watch(logisticsNotificationsRefreshSignalProvider);
    Future.microtask(refresh);
    return const LogisticsNotificationsState(isLoading: true);
  }

  Future<void> refresh() async {
    state = state.copyWith(
      items: const [],
      currentPage: 1,
      hasMoreData: true,
      errorMessage: '',
    );
    await _loadPage();
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMoreData) return;
    await _loadPage();
  }

  Future<void> markRead(DriverNotification notification) async {
    if (notification.isRead) return;
    await ref.read(logisticsRepositoryProvider).markNotificationRead(
          notification.id,
        );
    final now = DateTime.now();
    state = state.copyWith(
      items: [
        for (final item in state.items)
          item.id == notification.id ? item.copyWith(readAt: now) : item,
      ],
    );
    ref.read(logisticsNotificationsRefreshSignalProvider.notifier).state++;
  }

  Future<void> _loadPage() async {
    state = state.copyWith(isLoading: true);
    try {
      final page =
          await ref.read(logisticsRepositoryProvider).getDriverNotifications(
                page: state.currentPage,
                pageSize: _pageSize,
              );
      final merged = state.currentPage == 1 ? page : [...state.items, ...page];
      state = state.copyWith(
        items: merged,
        isLoading: false,
        hasMoreData: page.length >= _pageSize,
        currentPage: state.currentPage + 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final logisticsNotificationsProvider = NotifierProvider<
    LogisticsNotificationsNotifier,
    LogisticsNotificationsState>(LogisticsNotificationsNotifier.new);

final logisticsNotificationsRefreshSignalProvider = StateProvider<int>(
  (ref) => 0,
);

final logisticsUnreadNotificationsCountProvider = FutureProvider<int>((ref) async {
  ref.watch(logisticsNotificationsRefreshSignalProvider);
  final notifications =
      await ref.watch(logisticsRepositoryProvider).getDriverNotifications(
            page: 1,
            pageSize: 50,
          );
  return notifications.where((item) => !item.isRead).length;
});
