import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_providers.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/main.dart' show pushNotificationsProvider;
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';

/// Estado de la pantalla «Crear reclamo».
class ReclameCreateUiState {
  const ReclameCreateUiState({
    this.user,
    this.pallet = const [],
    this.selectedPalets = const [],
    this.isLoading = false,
    this.currentPage = 1,
    this.hasMoreData = true,
    this.isSearching = false,
    this.searchTerm = '',
    this.searchQuery = '',
    this.isSearchExpanded = false,
    this.errorMessage = '',
  });

  final User? user;
  final List<Pallet> pallet;
  final List<Pallet> selectedPalets;
  final bool isLoading;
  final int currentPage;
  final bool hasMoreData;
  final bool isSearching;
  final String searchTerm;
  final String searchQuery;
  final bool isSearchExpanded;
  final String errorMessage;

  ReclameCreateUiState copyWith({
    User? user,
    List<Pallet>? pallet,
    List<Pallet>? selectedPalets,
    bool? isLoading,
    int? currentPage,
    bool? hasMoreData,
    bool? isSearching,
    String? searchTerm,
    String? searchQuery,
    bool? isSearchExpanded,
    String? errorMessage,
  }) {
    return ReclameCreateUiState(
      user: user ?? this.user,
      pallet: pallet ?? this.pallet,
      selectedPalets: selectedPalets ?? this.selectedPalets,
      isLoading: isLoading ?? this.isLoading,
      currentPage: currentPage ?? this.currentPage,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      isSearching: isSearching ?? this.isSearching,
      searchTerm: searchTerm ?? this.searchTerm,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ReclamoSubmitResult {
  const ReclamoSubmitResult({required this.message});

  final String message;
}

/// ViewModel: búsqueda de pallets, selección y envío del reclamo (Dio).
class ReclameCreateNotifier extends AutoDisposeNotifier<ReclameCreateUiState> {
  static const _pageSize = 10;

  final FocusNode focusNode = FocusNode();
  Timer? _searchDebounce;
  StreamSubscription<ConnectivityResult>? _connSub;
  final Connectivity _connectivity = Connectivity();
  bool _palletRequestInFlight = false;
  bool _pendingLoad = false;

  @override
  ReclameCreateUiState build() {
    ref.onDispose(() {
      _searchDebounce?.cancel();
      _connSub?.cancel();
      focusNode.dispose();
    });

    Future.microtask(_bootstrap);
    _connSub = _connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        loadPallets();
      }
    });

    return const ReclameCreateUiState();
  }

  Future<void> _bootstrap() async {
    state = state.copyWith(isLoading: true);
    final user = await ref.read(sessionUserProvider.future);
    if ((user.id ?? '').isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'No hay sesión del portal. Inicia sesión desde el menú Pallets.',
      );
      return;
    }
    state = state.copyWith(user: user);
    await pushNotificationsProvider.initPushNotifications();
    await loadPallets();
  }

  Future<void> loadPallets({String? searchTerm}) async {
    if (_palletRequestInFlight) {
      _pendingLoad = true;
      return;
    }
    if (!state.hasMoreData) return;

    final effectiveSearchTerm = searchTerm ?? state.searchTerm;
    final requestedPage = state.currentPage;

    _palletRequestInFlight = true;
    state = state.copyWith(isLoading: true, errorMessage: '');

    try {
      final palletsRepo = ref.read(palletsRepositoryProvider);
      final newPallets = await palletsRepo.getAllPalets(
        searchTerm: effectiveSearchTerm,
        page: requestedPage,
        pageSize: _pageSize,
      );

      // Descarta respuestas de una búsqueda anterior.
      if (effectiveSearchTerm != state.searchTerm ||
          requestedPage != state.currentPage) {
        return;
      }

      if (newPallets.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasMoreData: false,
          pallet: requestedPage == 1 ? const [] : state.pallet,
        );
      } else {
        final merged = requestedPage == 1
            ? <Pallet>[]
            : List<Pallet>.from(state.pallet);
        final knownIds = merged.map((pallet) => pallet.id).toSet();
        var addedCount = 0;
        for (final pallet in newPallets) {
          if (pallet.id != null && knownIds.add(pallet.id)) {
            merged.add(pallet);
            addedCount++;
          }
        }

        state = state.copyWith(
          isLoading: false,
          // Detiene la carga si el servidor repite la página anterior.
          hasMoreData: newPallets.length >= _pageSize && addedCount > 0,
          currentPage: requestedPage + 1,
          pallet: merged,
        );
      }
    } catch (e) {
      if (effectiveSearchTerm == state.searchTerm) {
        state = state.copyWith(isLoading: false, errorMessage: e.toString());
      }
    } finally {
      _palletRequestInFlight = false;
      if (_pendingLoad) {
        _pendingLoad = false;
        unawaited(loadPallets());
      }
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMoreData) return;
    await loadPallets(searchTerm: state.searchTerm);
  }

  List<Pallet> filteredPaletsForOverlay() {
    if (state.pallet.isEmpty) return [];
    final q = state.searchQuery.toLowerCase();
    if (q.isEmpty) return state.pallet;
    return state.pallet
        .where((p) => (p.descripcion ?? '').toLowerCase().contains(q))
        .toList();
  }

  void toggleSearchExpanded() {
    state = state.copyWith(isSearchExpanded: !state.isSearchExpanded);
  }

  void clearSearch() {
    state = state.copyWith(
      searchTerm: '',
      searchQuery: '',
      isSearchExpanded: false,
    );
    focusNode.unfocus();
  }

  void onSearchTextChanged(String text) {
    state = state.copyWith(searchQuery: text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      final term = text.trim();
      state = state.copyWith(
        searchTerm: term,
        currentPage: 1,
        hasMoreData: true,
        pallet: const [],
        isSearching: false,
      );
      if (term.isEmpty) {
        loadPallets();
      } else {
        loadPallets(searchTerm: term);
      }
    });
  }

  void selectPalet(String paletId, String description) {
    final idx = state.pallet.indexWhere((p) => p.id == paletId);
    if (idx < 0) return;
    final palletToUpdate = state.pallet[idx];
    if (palletToUpdate.applicationUserId == state.user?.id) return;

    if (state.selectedPalets.any((p) => p.id == paletId)) {
      state = state.copyWith(isSearchExpanded: false);
      focusNode.unfocus();
      return;
    }

    palletToUpdate.isSelected = true;
    state = state.copyWith(
      selectedPalets: [...state.selectedPalets, palletToUpdate],
      isSearchExpanded: false,
    );
    focusNode.unfocus();
  }

  void removeSelectedPalet(String paletId) {
    for (final p in state.pallet) {
      if (p.id == paletId) p.isSelected = false;
    }
    state = state.copyWith(
      selectedPalets: [
        for (final p in state.selectedPalets)
          if (p.id != paletId) p,
      ],
    );
  }

  /// Crea el reclamo en el servidor. La UI muestra diálogos de carga/resultado.
  Future<ReclamoSubmitResult> submitReclamo() async {
    final user = state.user;
    if (user == null || (user.id ?? '').isEmpty) {
      throw Exception('La sesión del usuario no es válida.');
    }
    if (state.selectedPalets.isEmpty) {
      throw Exception('Selecciona al menos un pallet.');
    }

    final transfer = Transfer(
      codigoInterno: DateTime.now().toString(),
      fechaEnvio: DateTime.now(),
      idUserEnvia: user.id ?? '',
      nombreUserEnvia: '${user.nombres} ${user.apellidos}',
      estado: 'Por reclamar',
      palets: state.selectedPalets,
      jsonPalets: jsonEncode(
        state.selectedPalets
            .map((p) => int.tryParse(p.id ?? '0') ?? 0)
            .toList(),
      ),
    );

    final repo = ref.read(transfersRepositoryProvider);
    final response = await repo.createReclamo(transfer);
    return ReclamoSubmitResult(message: response.message ?? '');
  }
}

final reclameCreateNotifierProvider =
    NotifierProvider.autoDispose<ReclameCreateNotifier, ReclameCreateUiState>(
      ReclameCreateNotifier.new,
    );
