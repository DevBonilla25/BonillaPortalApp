import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';

/// Estado del listado de transferencias del usuario.
class TransfersListUiState {
  const TransfersListUiState({
    this.transfers = const [],
    this.isLoading = false,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.searchTerm = '',
  });

  final List<Transfer> transfers;
  final bool isLoading;
  final bool hasMoreData;
  final int currentPage;
  final String searchTerm;

  TransfersListUiState copyWith({
    List<Transfer>? transfers,
    bool? isLoading,
    bool? hasMoreData,
    int? currentPage,
    String? searchTerm,
  }) {
    return TransfersListUiState(
      transfers: transfers ?? this.transfers,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      searchTerm: searchTerm ?? this.searchTerm,
    );
  }
}

/// ViewModel del historial de transferencias (paginación + búsqueda por nombre en API).
class TransfersListNotifier extends FamilyNotifier<TransfersListUiState, String> {
  Timer? _searchDebounce;
  late String _userId;

  @override
  TransfersListUiState build(String userId) {
    _userId = userId;
    ref.onDispose(() => _searchDebounce?.cancel());
    Future.microtask(refresh);
    return const TransfersListUiState(isLoading: true);
  }

  Future<void> refresh() async {
    _searchDebounce?.cancel();
    state = state.copyWith(
      currentPage: 1,
      hasMoreData: true,
      transfers: const [],
      isLoading: false,
    );
    await _loadPage();
  }

  Future<void> loadMore() async {
    if (state.searchTerm.trim().isNotEmpty) return;
    if (state.isLoading || !state.hasMoreData) return;
    await _loadPage();
  }

  void onSearchTextChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 800), () async {
      final trimmed = text.trim();
      state = state.copyWith(
        searchTerm: trimmed,
        currentPage: 1,
        hasMoreData: trimmed.isEmpty,
        transfers: const [],
      );
      await _loadPage();
    });
  }

  void updateTransfer(Transfer updated) {
    final i = state.transfers.indexWhere((t) => t.id == updated.id);
    if (i == -1) return;
    final next = [...state.transfers]..[i] = updated;
    state = state.copyWith(transfers: next);
  }

  Future<void> _loadPage() async {
    if (!state.hasMoreData && state.searchTerm.isEmpty) return;

    state = state.copyWith(isLoading: true);
    try {
      final repo = ref.read(transfersRepositoryProvider);
      final List<Transfer> page;

      if (state.searchTerm.isNotEmpty) {
        page = await repo.getTransfersByUserAndName(_userId, state.searchTerm);
        state = state.copyWith(
          isLoading: false,
          hasMoreData: false,
          transfers: page,
          currentPage: 1,
        );
        return;
      }

      page = await repo.getTransfersByUser(
        _userId,
        page: state.currentPage,
        pageSize: 10,
      );

      if (page.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasMoreData: false,
          transfers: state.currentPage == 1 ? const [] : state.transfers,
        );
      } else {
        final merged = state.currentPage == 1
            ? page
            : [...state.transfers, ...page];
        state = state.copyWith(
          isLoading: false,
          hasMoreData: page.length >= 10,
          currentPage: state.currentPage + 1,
          transfers: merged,
        );
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  static Color colorForStatus(String? status) {
    switch (status ?? '') {
      case 'Por recibir':
        return Colors.grey;
      case 'Recibido':
        return Colors.green;
      case 'Anulado':
        return Colors.orangeAccent;
      case 'Rechazado':
        return Colors.red;
      case 'Disponible':
        return Colors.green;
      case 'En transferencia':
        return Colors.red;
      case 'Reclamado':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

final transfersListNotifierProvider =
    NotifierProvider.family<TransfersListNotifier, TransfersListUiState, String>(
  TransfersListNotifier.new,
);
