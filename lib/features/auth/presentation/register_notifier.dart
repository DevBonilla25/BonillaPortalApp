import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/auth/data/auth_repository.dart';
import 'package:bonilla_portal/features/auth/presentation/auth_providers.dart';
import 'package:bonilla_portal/core/network/network_helper.dart';

/// Resultado del registro para la vista (toast + navegación).
class RegisterSubmitResult {
  const RegisterSubmitResult._({
    required this.isSuccess,
    this.message = '',
  });

  const RegisterSubmitResult.success(String message)
      : this._(isSuccess: true, message: message);

  const RegisterSubmitResult.error(String message)
      : this._(isSuccess: false, message: message);

  const RegisterSubmitResult.silent() : this._(isSuccess: false, message: '');

  final bool isSuccess;
  final String message;
}

class RegisterUiState {
  const RegisterUiState({this.isSubmitting = false});

  final bool isSubmitting;

  RegisterUiState copyWith({bool? isSubmitting}) {
    return RegisterUiState(isSubmitting: isSubmitting ?? this.isSubmitting);
  }
}

/// ViewModel del registro (MVVM + Riverpod).
class RegisterNotifier extends AutoDisposeNotifier<RegisterUiState> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController razonSocialController = TextEditingController();
  final TextEditingController documentController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  RegisterUiState build() {
    ref.onDispose(() {
      firstNameController.dispose();
      lastNameController.dispose();
      razonSocialController.dispose();
      documentController.dispose();
      emailController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
    });
    return const RegisterUiState();
  }

  void _submitting(bool v) {
    state = state.copyWith(isSubmitting: v);
  }

  String? _validatePassword(String password) {
    if (password.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'La contraseña debe contener al menos una minúscula';
    }
    if (!RegExp(r'\d').hasMatch(password)) {
      return 'La contraseña debe contener al menos un dígito';
    }
    if (!RegExp(r'[^\w\s]').hasMatch(password)) {
      return 'La contraseña debe contener al menos un carácter no alfanumérico';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'La contraseña debe contener al menos una mayúscula';
    }
    return null;
  }

  Future<RegisterSubmitResult> submit(BuildContext context) async {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final razonSocial = razonSocialController.text.trim();
    final userName = documentController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        razonSocial.isEmpty ||
        userName.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      return const RegisterSubmitResult.error('Debes ingresar todos los campos');
    }

    if (!EmailValidator.validate(email)) {
      return const RegisterSubmitResult.error('Correo inválido');
    }

    final pwdErr = _validatePassword(password);
    if (pwdErr != null) {
      return RegisterSubmitResult.error(pwdErr);
    }

    if (password != confirmPassword) {
      return const RegisterSubmitResult.error('Las contraseñas no coinciden');
    }

    if (!await NetworkHelper.checkInternetConnection(context)) {
      return const RegisterSubmitResult.silent();
    }
    if (!context.mounted) {
      return const RegisterSubmitResult.silent();
    }

    _submitting(true);
    NetworkHelper.showLoadingDialog(context);
    try {
      final responseApi = await _repo.register(
        firstName: firstName,
        lastName: lastName,
        userName: userName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );

      if (responseApi.status == 201) {
        return RegisterSubmitResult.success(responseApi.detail ?? '');
      }
      return RegisterSubmitResult.error(responseApi.detail ?? 'Error al registrar');
    } catch (e) {
      return RegisterSubmitResult.error(e.toString());
    } finally {
      if (context.mounted) {
        NetworkHelper.closeLoadingDialog(context);
      }
      _submitting(false);
    }
  }
}

final registerNotifierProvider =
    NotifierProvider.autoDispose<RegisterNotifier, RegisterUiState>(
  RegisterNotifier.new,
);
