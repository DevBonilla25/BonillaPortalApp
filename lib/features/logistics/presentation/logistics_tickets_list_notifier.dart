import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_ticket.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class LogisticsTicketsListUiState {
  const LogisticsTicketsListUiState({
    this.tickets = const [],
    this.isLoading = false,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.errorMessage = '',
  });

  final List<LogisticsTicket> tickets;
  final bool isLoading;
  final bool hasMoreData;
  final int currentPage;
  final String errorMessage;

  LogisticsTicketsListUiState copyWith({
    List<LogisticsTicket>? tickets,
    bool? isLoading,
    bool? hasMoreData,
    int? currentPage,
    String? errorMessage,
  }) {
    return LogisticsTicketsListUiState(
      tickets: tickets ?? this.tickets,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class LogisticsTicketsListArgs {
  const LogisticsTicketsListArgs({
    required this.userId,
    required this.role,
    this.scope = 'active',
    this.status,
  });

  final String userId;
  final String role;
  final String scope;
  final String? status;

  @override
  bool operator ==(Object other) {
    return other is LogisticsTicketsListArgs &&
        other.userId == userId &&
        other.role == role &&
        other.scope == scope &&
        other.status == status;
  }

  @override
  int get hashCode => Object.hash(userId, role, scope, status);
}

class LogisticsTicketsListNotifier
    extends FamilyNotifier<LogisticsTicketsListUiState, LogisticsTicketsListArgs> {
  late LogisticsTicketsListArgs _args;

  @override
  LogisticsTicketsListUiState build(LogisticsTicketsListArgs arg) {
    _args = arg;
    ref.watch(logisticsTicketsRefreshSignalProvider);
    Future.microtask(refresh);
    return const LogisticsTicketsListUiState(isLoading: true);
  }

  Future<void> refresh() async {
    state = state.copyWith(
      tickets: const [],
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

  Future<void> _loadPage() async {
    if (_args.userId.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        hasMoreData: false,
        errorMessage: 'No se encontro informacion de sesion',
      );
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final page = await ref.read(logisticsRepositoryProvider).getTicketsPage(
            userId: _args.userId,
            role: _args.role,
            scope: _args.scope,
            status: _args.status,
            page: state.currentPage,
          );

      if (page.tickets.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasMoreData: false,
          tickets: state.currentPage == 1 ? const [] : state.tickets,
        );
        return;
      }

      final merged = state.currentPage == 1
          ? page.tickets
          : [...state.tickets, ...page.tickets];
      state = state.copyWith(
        tickets: merged,
        isLoading: false,
        hasMoreData: page.hasMoreData,
        currentPage: state.currentPage + 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final logisticsTicketsListNotifierProvider = NotifierProvider.family<
    LogisticsTicketsListNotifier,
    LogisticsTicketsListUiState,
    LogisticsTicketsListArgs>(LogisticsTicketsListNotifier.new);
