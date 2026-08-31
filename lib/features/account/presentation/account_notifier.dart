import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bonilla_portal/features/account/data/account_repository.dart';
import 'package:bonilla_portal/features/account/presentation/account_providers.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';
import 'package:bonilla_portal/core/utils/my_snackbar.dart';
import 'package:bonilla_portal/core/network/network_helper.dart';

class AccountUiState {
  const AccountUiState({
    this.user,
    this.isLoading = true,
    this.isSaving = false,
    this.localAvatarFile,
    this.errorMessage,
  });

  final User? user;
  final bool isLoading;
  final bool isSaving;
  final File? localAvatarFile;
  final String? errorMessage;

  AccountUiState copyWith({
    User? user,
    bool? isLoading,
    bool? isSaving,
    File? localAvatarFile,
    String? errorMessage,
    bool clearLocalAvatar = false,
    bool clearError = false,
  }) {
    return AccountUiState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      localAvatarFile:
          clearLocalAvatar ? null : (localAvatarFile ?? this.localAvatarFile),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// ViewModel de Mi cuenta (MVVM + Riverpod).
class AccountNotifier extends AutoDisposeNotifier<AccountUiState> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  AccountRepository get _repo => ref.read(accountRepositoryProvider);

  @override
  AccountUiState build() {
    ref.onDispose(() {
      nameController.dispose();
      lastnameController.dispose();
      phoneController.dispose();
    });
    Future.microtask(_bootstrap);
    return const AccountUiState();
  }

  Future<void> _bootstrap() async {
    try {
      final authRepo = ref.read(logisticsAuthRepositoryProvider);
      var user = ref.read(logisticsSessionUserProvider).valueOrNull;
      user ??= await authRepo.readCachedUser();
      if (user == null || (user.id ?? '').isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'No se encontró sesión de logística. Inicia sesión de nuevo.',
        );
        return;
      }
      nameController.text = user.nombres ?? '';
      lastnameController.text = user.apellidos ?? '';
      phoneController.text = user.telefono ?? '';
      state = state.copyWith(user: user, isLoading: false, clearError: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  void setLocalAvatar(File? file) {
    if (file == null) {
      state = state.copyWith(clearLocalAvatar: true);
    } else {
      state = state.copyWith(localAvatarFile: file);
    }
  }

  Future<void> pickImage(ImageSource source, BuildContext context) async {
    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null) return;
    setLocalAvatar(File(picked.path));
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> save(BuildContext context) async {
    final user = state.user;
    if (user == null) return;

    final name = nameController.text.trim();
    final lastname = lastnameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || lastname.isEmpty || phone.isEmpty) {
      MySnackbar.show(context, 'Debes ingresar todos los campos');
      return;
    }

    if (!await NetworkHelper.checkInternetConnection(context)) {
      return;
    }
    if (!context.mounted) return;

    state = state.copyWith(isSaving: true);
    try {
      final myUser = User(
        id: user.id,
        nombres: name,
        apellidos: lastname,
        telefono: phone,
      );

      final responseApi = await _repo.updateProfile(myUser, state.localAvatarFile);

      if (responseApi.status == 201) {
        Fluttertoast.showToast(msg: responseApi.detail ?? '');
        final fresh = await _repo.fetchUserById(myUser.id ?? '');
        await _repo.persistPortalUser(fresh);
        ref.invalidate(sessionUserProvider);
        ref.invalidate(logisticsSessionUserProvider);
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            'home',
            (route) => false,
          );
        }
      } else {
        Fluttertoast.showToast(msg: responseApi.detail ?? 'Error al actualizar');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }
}

final accountNotifierProvider =
    NotifierProvider.autoDispose<AccountNotifier, AccountUiState>(
  AccountNotifier.new,
);
