import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/core/notifications/logistics_fcm_token_sync_service.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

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

/// Login contra el backend logístico (Laravel Sanctum).
class LoginNotifier extends AutoDisposeNotifier<bool> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  get _authRepo => ref.read(logisticsAuthRepositoryProvider);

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

  /// Solo true si hay sesión Laravel válida (misma regla que el splash).
  Future<bool> bootstrap() async {
    return _authRepo.hasValidSession();
  }

  Future<LoginSubmitResult> submit(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      return const LoginSubmitResult.error('Debes ingresar todos los campos');
    }

    _loading(true);
    try {
      final result = await _authRepo.login(email, password);
      if (result.success && result.user != null) {
        await LogisticsFcmTokenSyncService().syncIfPossible(force: true);
        ref.invalidate(logisticsSessionUserProvider);
        final name = result.user!.nombres ??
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

final loginNotifierProvider =
    NotifierProvider.autoDispose<LoginNotifier, bool>(LoginNotifier.new);
