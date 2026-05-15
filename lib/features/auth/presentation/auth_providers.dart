import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/auth/data/auth_repository.dart';
import 'package:bonilla_portal/core/network/environment.dart';

/// Cliente HTTP solo para auth (URL base del portal).
final authDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiBonillaPortal,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      // Igual que antes con http: leer el cuerpo aunque el código no sea 200.
      validateStatus: (code) => code != null,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(dio: ref.watch(authDioProvider));
});
