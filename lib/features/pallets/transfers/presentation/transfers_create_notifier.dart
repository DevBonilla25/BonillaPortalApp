import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_providers.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/main.dart' show pushNotificationsProvider;
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/auth/data/users_provider.dart';

/// Estado de «Nueva transferencia».
class TransfersCreateUiState {
  const TransfersCreateUiState({
    this.user,
    this.users = const [],
    this.pallet = const [],
    this.selectedPallets = const [],
    this.selectedUserId = '',
    this.selectedUserName = '',
    this.selectedUserLastName = '',
    this.selectedUserToken = '',
    this.isSearchExpanded = false,
    this.palletsLoading = false,
    this.usersLoading = false,
    this.palletCurrentPage = 1,
    this.palletHasMore = true,
    this.useAdvancedPalletSelection = false,
    this.searchQuery = '',
    this.palletSearchTerm = '',
    this.errorMessage = '',
    this.imagePath,
  });

  final User? user;
  final List<User> users;
  final List<Pallet> pallet;
  final List<Pallet> selectedPallets;
  final String selectedUserId;
  final String selectedUserName;
  final String selectedUserLastName;
  final String selectedUserToken;
  final bool isSearchExpanded;
  final bool palletsLoading;
  final bool usersLoading;
  final int palletCurrentPage;
  final bool palletHasMore;
  final bool useAdvancedPalletSelection;
  final String searchQuery;
  final String palletSearchTerm;
  final String errorMessage;
  final String? imagePath;

  TransfersCreateUiState copyWith({
    User? user,
    List<User>? users,
    List<Pallet>? pallet,
    List<Pallet>? selectedPallets,
    String? selectedUserId,
    String? selectedUserName,
    String? selectedUserLastName,
    String? selectedUserToken,
    bool? isSearchExpanded,
    bool? palletsLoading,
    bool? usersLoading,
    int? palletCurrentPage,
    bool? palletHasMore,
    bool? useAdvancedPalletSelection,
    String? searchQuery,
    String? palletSearchTerm,
    String? errorMessage,
    String? imagePath,
    bool clearImage = false,
  }) {
    return TransfersCreateUiState(
      user: user ?? this.user,
      users: users ?? this.users,
      pallet: pallet ?? this.pallet,
      selectedPallets: selectedPallets ?? this.selectedPallets,
      selectedUserId: selectedUserId ?? this.selectedUserId,
      selectedUserName: selectedUserName ?? this.selectedUserName,
      selectedUserLastName: selectedUserLastName ?? this.selectedUserLastName,
      selectedUserToken: selectedUserToken ?? this.selectedUserToken,
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      palletsLoading: palletsLoading ?? this.palletsLoading,
      usersLoading: usersLoading ?? this.usersLoading,
      palletCurrentPage: palletCurrentPage ?? this.palletCurrentPage,
      palletHasMore: palletHasMore ?? this.palletHasMore,
      useAdvancedPalletSelection:
          useAdvancedPalletSelection ?? this.useAdvancedPalletSelection,
      searchQuery: searchQuery ?? this.searchQuery,
      palletSearchTerm: palletSearchTerm ?? this.palletSearchTerm,
      errorMessage: errorMessage ?? this.errorMessage,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }
}

class TransferSubmitResult {
  const TransferSubmitResult({required this.message});

  final String message;
}

/// ViewModel: usuarios, pallets del usuario, imagen opcional y envío (Dio).
class TransfersCreateNotifier
    extends AutoDisposeNotifier<TransfersCreateUiState> {
  static const _advancedPageSize = 10;
  static const _simpleModeLimit = 30;

  final FocusNode focusNode = FocusNode();
  final UsersProvider _usersProvider = UsersProvider();
  StreamSubscription<ConnectivityResult>? _connSub;
  Timer? _palletSearchDebounce;
  final Connectivity _connectivity = Connectivity();
  bool _palletRequestInFlight = false;
  bool _pendingPalletLoad = false;

  @override
  TransfersCreateUiState build() {
    ref.onDispose(() {
      _connSub?.cancel();
      _palletSearchDebounce?.cancel();
      focusNode.dispose();
    });

    Future.microtask(_bootstrap);
    _connSub = _connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        unawaited(fetchUsers());
        unawaited(_reloadPaletsFromStart());
      }
    });

    return const TransfersCreateUiState();
  }

  Future<void> _bootstrap() async {
    state = state.copyWith(palletsLoading: true);
    final user = await ref.read(sessionUserProvider.future);
    if ((user.id ?? '').isEmpty) {
      state = state.copyWith(
        palletsLoading: false,
        errorMessage:
            'No hay sesión del portal. Inicia sesión desde el menú Pallets.',
      );
      return;
    }
    state = state.copyWith(
      user: user,
      useAdvancedPalletSelection: _isBodeguero(user),
    );
    await pushNotificationsProvider.initPushNotifications();
    await fetchUsers();
    await loadPalletsById();
  }

  bool _isBodeguero(User user) {
    return (user.rol ?? '').trim().toLowerCase() == 'bodeguero';
  }

  int get _palletPageSize {
    final user = state.user;
    if (user != null && _isBodeguero(user)) return _advancedPageSize;
    return _simpleModeLimit + 1;
  }

  Future<void> _reloadPaletsFromStart() async {
    state = state.copyWith(
      palletCurrentPage: 1,
      palletHasMore: true,
      pallet: const [],
      selectedPallets: const [],
      palletSearchTerm: '',
    );
    await loadPalletsById();
  }

  Future<void> refreshData() async {
    state = state.copyWith(
      palletCurrentPage: 1,
      palletHasMore: true,
      pallet: const [],
      selectedUserId: '',
      selectedUserName: '',
      selectedUserLastName: '',
      selectedUserToken: '',
      clearImage: true,
    );
    await loadPalletsById();
  }

  Future<void> fetchUsers() async {
    state = state.copyWith(usersLoading: true, errorMessage: '');
    try {
      await _usersProvider.init(null);
      final users = await _usersProvider.getUsers();
      if (users.isEmpty) {
        state = state.copyWith(
          usersLoading: false,
          errorMessage: 'No se pudieron cargar los usuarios',
        );
        return;
      }
      state = state.copyWith(users: users, usersLoading: false);
    } catch (e) {
      state = state.copyWith(usersLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> loadPalletsById() async {
    final uid = state.user?.id ?? '';
    if (uid.isEmpty) return;
    if (_palletRequestInFlight) {
      _pendingPalletLoad = true;
      return;
    }
    if (!state.palletHasMore) return;

    final requestedPage = state.palletCurrentPage;
    final requestedSearchTerm = state.palletSearchTerm;
    final requestedPageSize = _palletPageSize;
    _palletRequestInFlight = true;
    state = state.copyWith(palletsLoading: true);

    try {
      final repo = ref.read(palletsRepositoryProvider);
      final newPallets = await repo.getPaletsByUser(
        uid,
        searchTerm: requestedSearchTerm,
        page: requestedPage,
        pageSize: requestedPageSize,
      );

      if (requestedSearchTerm != state.palletSearchTerm ||
          requestedPage != state.palletCurrentPage) {
        return;
      }

      if (newPallets.isEmpty) {
        state = state.copyWith(
          palletsLoading: false,
          palletHasMore: false,
          pallet: requestedPage == 1 ? const [] : state.pallet,
        );
      } else {
        final selectedIds = state.selectedPallets.map((p) => p.id).toSet();
        for (final pallet in newPallets) {
          pallet.isSelected = selectedIds.contains(pallet.id);
        }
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
        final shouldUseAdvancedSelection =
            state.useAdvancedPalletSelection ||
            (requestedPage == 1 &&
                requestedSearchTerm.isEmpty &&
                newPallets.length > _simpleModeLimit);
        state = state.copyWith(
          palletsLoading: false,
          palletHasMore:
              newPallets.length >= requestedPageSize && addedCount > 0,
          palletCurrentPage: requestedPage + 1,
          pallet: merged,
          useAdvancedPalletSelection: shouldUseAdvancedSelection,
        );
      }
    } catch (e) {
      if (requestedSearchTerm == state.palletSearchTerm) {
        state = state.copyWith(
          palletsLoading: false,
          errorMessage: e.toString(),
        );
      }
    } finally {
      _palletRequestInFlight = false;
      if (_pendingPalletLoad) {
        _pendingPalletLoad = false;
        unawaited(loadPalletsById());
      }
    }
  }

  List<User> filteredUsers() {
    if (state.users.isEmpty) return [];
    final q = state.searchQuery.toLowerCase();
    if (q.isEmpty) return state.users;
    return state.users.where((u) {
      final fullName =
          '${u.razonSocial ?? ''} ${u.nombres ?? ''} ${u.apellidos ?? ''} ${u.rol ?? ''}';
      return fullName.toLowerCase().contains(q);
    }).toList();
  }

  void toggleSearchExpanded() {
    state = state.copyWith(isSearchExpanded: !state.isSearchExpanded);
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void closeSearchOverlay() {
    state = state.copyWith(isSearchExpanded: false);
    focusNode.unfocus();
  }

  void selectUser(User u) {
    state = state.copyWith(
      selectedUserId: u.id ?? '',
      selectedUserName: u.nombres ?? '',
      selectedUserLastName: u.apellidos ?? '',
      selectedUserToken: u.firebaseToken ?? '',
      isSearchExpanded: false,
    );
    focusNode.unfocus();
  }

  void handleCheckboxChange(bool isSelected, Pallet pallet) {
    pallet.isSelected = isSelected;
    final selected = List<Pallet>.from(state.selectedPallets);
    if (isSelected) {
      if (!selected.any((current) => current.id == pallet.id)) {
        selected.add(pallet);
      }
    } else {
      selected.removeWhere((current) => current.id == pallet.id);
    }
    state = state.copyWith(
      pallet: [...state.pallet],
      selectedPallets: selected,
    );
  }

  void onPalletSearchChanged(String text) {
    _palletSearchDebounce?.cancel();
    _palletSearchDebounce = Timer(const Duration(milliseconds: 600), () {
      state = state.copyWith(
        palletSearchTerm: text.trim(),
        palletCurrentPage: 1,
        palletHasMore: true,
        pallet: const [],
      );
      loadPalletsById();
    });
  }

  Future<void> clearPalletSearch() async {
    _palletSearchDebounce?.cancel();
    state = state.copyWith(
      palletSearchTerm: '',
      palletCurrentPage: 1,
      palletHasMore: true,
      pallet: const [],
    );
    await loadPalletsById();
  }

  Future<void> pickImage(ImageSource source, BuildContext dialogContext) async {
    final picked = await ImagePicker().pickImage(source: source);
    if (dialogContext.mounted) Navigator.pop(dialogContext);
    if (picked == null) return;
    state = state.copyWith(imagePath: picked.path);
  }

  Future<TransferSubmitResult> submitTransfer() async {
    final user = state.user;
    if (user == null || (user.id ?? '').isEmpty) {
      throw Exception('La sesión del usuario no es válida.');
    }
    if (state.selectedUserId.isEmpty) {
      throw Exception('Selecciona el usuario receptor.');
    }
    final selected = state.selectedPallets;
    if (selected.isEmpty) throw Exception('Selecciona al menos un pallet.');

    final transfer = Transfer(
      codigoInterno: DateTime.now().toString(),
      fechaEnvio: DateTime.now(),
      idUserEnvia: user.id ?? '',
      nombreUserEnvia: '${user.nombres} ${user.apellidos}',
      idUserRecibe: state.selectedUserId,
      nombreUserRecibe:
          '${state.selectedUserName} ${state.selectedUserLastName}'.trim(),
      estado: 'Por Recibir',
      palets: selected,
      jsonPalets: jsonEncode(
        selected.map((p) => int.tryParse(p.id ?? '0') ?? 0).toList(),
      ),
    );

    final file = state.imagePath != null && state.imagePath!.isNotEmpty
        ? File(state.imagePath!)
        : null;
    final response = await ref
        .read(transfersRepositoryProvider)
        .createTransferWithImage(transfer, file);
    return TransferSubmitResult(message: response.message ?? '');
  }

  void sendNotificationToReceiver() {
    final token = state.selectedUserToken;
    if (token.isEmpty) return;
    pushNotificationsProvider.sendMessage(
      token,
      const {'click_action': 'FLUTTER_NOTIFICATION_CLICK'},
      'Has recibido una nueva transferencia',
      '${state.user?.nombres ?? ''} ${state.user?.apellidos ?? ''} te ha realizado una transferencia de palets',
    );
  }
}

final transfersCreateNotifierProvider =
    NotifierProvider.autoDispose<
      TransfersCreateNotifier,
      TransfersCreateUiState
    >(TransfersCreateNotifier.new);
