import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransfersListUiState {
  const TransfersListUiState({
    this.transfers = const [],
    this.isLoading = false,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.searchTerm = '',
    this.errorMessage,
  });

  final List<Transfer> transfers;
  final bool isLoading;
  final bool hasMoreData;
  final int currentPage;
  final String searchTerm;
  final String? errorMessage;

  TransfersListUiState copyWith({
    List<Transfer>? transfers,
    bool? isLoading,
    bool? hasMoreData,
    int? currentPage,
    String? searchTerm,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TransfersListUiState(
      transfers: transfers ?? this.transfers,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      searchTerm: searchTerm ?? this.searchTerm,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class TransfersListNotifier
    extends FamilyNotifier<TransfersListUiState, String> {
  late String _userId;
  int _requestGeneration = 0;

  @override
  TransfersListUiState build(String userId) {
    _userId = userId;
    Future.microtask(() {
      if (_requestGeneration == 0) refresh();
    });
    return const TransfersListUiState(isLoading: true);
  }

  Future<void> refresh() async {
    final generation = ++_requestGeneration;
    state = state.copyWith(
      currentPage: 1,
      hasMoreData: true,
      transfers: const [],
      isLoading: false,
      clearError: true,
    );
    await _loadPage(generation);
  }

  /// Actualiza la primera página sin vaciar la lista ni mostrar un cargador.
  Future<void> refreshSilently() async {
    final generation = ++_requestGeneration;
    // Cancela visualmente cualquier carga inicial que estuviera en progreso.
    state = state.copyWith(isLoading: false, clearError: true);
    try {
      final repository = ref.read(transfersRepositoryProvider);
      final page = await repository.getTransfersByUser(
        _userId,
        page: 1,
        pageSize: 10,
      );
      if (generation != _requestGeneration) return;
      state = state.copyWith(
        transfers: page,
        currentPage: 2,
        hasMoreData: page.length >= 10,
        isLoading: false,
        searchTerm: '',
        clearError: true,
      );
    } catch (error) {
      if (generation != _requestGeneration) return;
      // Se conserva la lista visible si el refresco en segundo plano falla.
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'No se pudieron actualizar las transferencias: $error',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMoreData) return;
    await _loadPage(_requestGeneration);
  }

  Future<void> search(String text) async {
    final generation = ++_requestGeneration;
    state = state.copyWith(
      searchTerm: text.trim(),
      currentPage: 1,
      hasMoreData: true,
      transfers: const [],
      clearError: true,
    );
    await _loadPage(generation);
  }

  Future<void> clearSearch() async {
    final generation = ++_requestGeneration;
    state = state.copyWith(
      searchTerm: '',
      currentPage: 1,
      hasMoreData: true,
      transfers: const [],
      isLoading: false,
      clearError: true,
    );
    await _loadPage(generation);
  }

  Future<void> _loadPage(int generation) async {
    if (!state.hasMoreData) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repository = ref.read(transfersRepositoryProvider);
      final page = state.searchTerm.isEmpty
          ? await repository.getTransfersByUser(
              _userId,
              page: state.currentPage,
              pageSize: 10,
            )
          : await repository.getTransfersByUserAndName(
              _userId,
              state.searchTerm,
              page: state.currentPage,
              pageSize: 10,
            );

      if (generation != _requestGeneration) return;
      if (page.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasMoreData: false,
          transfers: state.currentPage == 1 ? const [] : state.transfers,
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        hasMoreData: page.length >= 10,
        currentPage: state.currentPage + 1,
        transfers: state.currentPage == 1
            ? page
            : [...state.transfers, ...page],
      );
    } catch (error) {
      if (generation != _requestGeneration) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'No se pudieron cargar las transferencias: $error',
      );
    }
  }

  static Color colorForStatus(String? status) {
    switch (status ?? '') {
      case 'Por recibir':
        return Colors.grey;
      case 'Recibido':
      case 'Disponible':
      case 'Reclamado':
        return Colors.green;
      case 'Anulado':
        return Colors.orangeAccent;
      case 'Rechazado':
      case 'En transferencia':
        return Colors.red;
      case 'En revisión':
        return Colors.amber.shade700;
      case 'Procesado parcialmente':
        return Colors.blueGrey;
      case 'Retirado por corrección':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }
}

final transfersListNotifierProvider =
    NotifierProvider.family<
      TransfersListNotifier,
      TransfersListUiState,
      String
    >(TransfersListNotifier.new);
