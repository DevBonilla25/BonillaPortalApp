import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/auth/data/auth_repository.dart';
import 'package:bonilla_portal/features/auth/presentation/auth_providers.dart';
import 'package:bonilla_portal/core/domain/response_api.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/network/network_helper.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_providers.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_providers.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_providers.dart';

/// Resultado del login: [isSuccess] y nombre para el toast, o mensaje de error (vacío = sin toast).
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

/// Pantalla de login: [state] es solo `true` mientras espera respuesta del servidor.
class LoginNotifier extends AutoDisposeNotifier<bool> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String? _firebaseToken;

  AuthRepository get _repo => ref.read(authRepositoryProvider);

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

  Future<void> _refreshFirebaseToken() async {
    try {
      _firebaseToken = await FirebaseMessaging.instance.getToken();
      _repo.saveFirebaseToken(_firebaseToken);
    } catch (e) {
      debugPrint('FCM token: $e');
    }
  }

  /// Al abrir la pantalla: token FCM y misma regla que antes para ir al home.
  Future<bool> bootstrap() async {
    final raw = await _repo.readUserJson();
    final user = User.fromJson(raw ?? {});
    await _refreshFirebaseToken();
    final t = user.firebaseToken;
    return t != null && t.isNotEmpty && t.length <= 1;
  }

  Future<LoginSubmitResult> submit(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      return const LoginSubmitResult.error('Debes ingresar todos los campos');
    }

    if (_firebaseToken == null || _firebaseToken!.isEmpty) {
      await _refreshFirebaseToken();
    }
    if (!context.mounted) {
      return const LoginSubmitResult.silent();
    }

    final token = _firebaseToken ?? '';
    if (token.isEmpty) {
      return const LoginSubmitResult.error(
        'No se pudo obtener el token del dispositivo',
      );
    }

    if (!await NetworkHelper.checkInternetConnection(context)) {
      return const LoginSubmitResult.silent();
    }

    _loading(true);
    try {
      final data = await _repo.login(email, password, token);
      if (data is User) {
        // Guardar antes de navegar evita que las pantallas lean al usuario anterior.
        await _repo.saveUser(data);
        ref.invalidate(catalogSessionUserProvider);
        ref.invalidate(palletsSessionUserProvider);
        ref.invalidate(transfersSessionUserProvider);
        return LoginSubmitResult.success(data.nombres ?? '');
      }
      if (data is ResponseApi) {
        return LoginSubmitResult.error(data.detail ?? '');
      }
      return const LoginSubmitResult.error('Error inesperado');
    } finally {
      _loading(false);
    }
  }
}

final loginNotifierProvider = NotifierProvider.autoDispose<LoginNotifier, bool>(
  LoginNotifier.new,
);
