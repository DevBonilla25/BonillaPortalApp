import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_providers.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';

/// Estado de la lista de pallets (paginación + búsqueda).
class PalletsListUiState {
  const PalletsListUiState({
    this.pallet = const [],
    this.isLoading = false,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.searchTerm = '',
  });

  final List<Pallet> pallet;
  final bool isLoading;
  final bool hasMoreData;
  final int currentPage;
  final String searchTerm;

  PalletsListUiState copyWith({
    List<Pallet>? pallet,
    bool? isLoading,
    bool? hasMoreData,
    int? currentPage,
    String? searchTerm,
  }) {
    return PalletsListUiState(
      pallet: pallet ?? this.pallet,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      searchTerm: searchTerm ?? this.searchTerm,
    );
  }
}

/// ViewModel del listado de pallets del usuario.
class PalletsListNotifier extends FamilyNotifier<PalletsListUiState, String> {
  Timer? _searchDebounce;
  late String _userId;

  @override
  PalletsListUiState build(String userId) {
    _userId = userId;
    ref.onDispose(() => _searchDebounce?.cancel());
    Future.microtask(() => refreshPallets());
    return const PalletsListUiState(isLoading: true);
  }

  Future<void> refreshPallets() async {
    _searchDebounce?.cancel();
    state = state.copyWith(
      currentPage: 1,
      hasMoreData: true,
      pallet: const [],
      isLoading: false,
    );
    await _loadPage();
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMoreData) return;
    await _loadPage();
  }

  void onSearchTextChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 800), () async {
      state = state.copyWith(
        searchTerm: text,
        currentPage: 1,
        hasMoreData: true,
        pallet: const [],
      );
      await _loadPage();
    });
  }

  Future<void> clearSearch() async {
    _searchDebounce?.cancel();
    state = state.copyWith(
      searchTerm: '',
      currentPage: 1,
      hasMoreData: true,
      pallet: const [],
    );
    await _loadPage();
  }

  Future<void> _loadPage() async {
    if (!state.hasMoreData) return;

    state = state.copyWith(isLoading: true);
    try {
      final repo = ref.read(palletsRepositoryProvider);
      final newPallets = await repo.getPaletsByUser(
        _userId,
        searchTerm: state.searchTerm,
        page: state.currentPage,
        pageSize: 10,
      );

      if (newPallets.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasMoreData: false,
          pallet: state.currentPage == 1 ? const [] : state.pallet,
        );
      } else {
        final merged = state.currentPage == 1
            ? newPallets
            : [...state.pallet, ...newPallets];
        state = state.copyWith(
          isLoading: false,
          hasMoreData: newPallets.length >= 10,
          currentPage: state.currentPage + 1,
          pallet: merged,
        );
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  static Color colorForStatus(String status) {
    switch (status) {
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

final palletsListNotifierProvider =
    NotifierProvider.family<PalletsListNotifier, PalletsListUiState, String>(
  PalletsListNotifier.new,
);
