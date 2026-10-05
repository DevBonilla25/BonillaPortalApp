import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:bonilla_portal/core/session/portal_session.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/auth/presentation/auth_providers.dart';

/// Resultado del login.
class LoginSubmitResult {
  const LoginSubmitResult._({
    required this.isSuccess,
    this.welcomeName = '',
    this.errorMessage = '',
  });

  const LoginSubmitResult.success(String name)
    : this._(isSuccess: true, welcomeName: name);

  const LoginSubmitResult.error(String message)
    : this._(isSuccess: false, errorMessage: message);

  const LoginSubmitResult.silent() : this._(isSuccess: false);

  final bool isSuccess;
  final String welcomeName;
  final String errorMessage;
}

/// Login principal de la edición Pallets contra el portal ASP.NET.
class LoginNotifier extends AutoDisposeNotifier<bool> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  get _authRepo => ref.read(authRepositoryProvider);

  @override
  bool build() {
    ref.onDispose(() {
      emailController.dispose();
      passwordController.dispose();
    });
    return false;
  }

  void _loading(bool value) {
    if (state == value) return;
    state = value;
  }

  /// Restaura directamente la sesión del portal de pallets.
  Future<bool> bootstrap() async {
    return PortalSession.hasPortalUser();
  }

  Future<LoginSubmitResult> submit(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      return const LoginSubmitResult.error('Debes ingresar todos los campos');
    }

    _loading(true);
    try {
      final firebaseToken = await FirebaseMessaging.instance.getToken() ?? '';
      final result = await _authRepo.tryLoginPortal(
        email,
        password,
        firebaseToken,
      );
      if (result.isSuccess && result.user != null) {
        await PortalSession.save(result.user!);
        ref.invalidate(sessionUserProvider);
        final name =
            result.user!.nombres ??
            result.user!.fullName ??
            result.user!.email ??
            '';
        return LoginSubmitResult.success(name);
      }
      return LoginSubmitResult.error(
        result.errorMessage.isNotEmpty
            ? result.errorMessage
            : 'Credenciales inválidas',
      );
    } catch (e) {
      return LoginSubmitResult.error('Error de conexión: $e');
    } finally {
      _loading(false);
    }
  }
}

final loginNotifierProvider = NotifierProvider.autoDispose<LoginNotifier, bool>(
  LoginNotifier.new,
);
