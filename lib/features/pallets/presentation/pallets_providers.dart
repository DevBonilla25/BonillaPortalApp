import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/pallets/data/pallets_repository.dart';
import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';

/// Cliente HTTP del portal para el módulo de pallets (misma base que auth).
final palletsDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiBonillaPortal,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      validateStatus: (code) => code != null,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final palletsRepositoryProvider = Provider<PalletsRepository>((ref) {
  return PalletsRepository(dio: ref.watch(palletsDioProvider));
});

/// Usuario en sesión (preferencias) para pantallas del módulo pallets.
final palletsSessionUserProvider = FutureProvider<User>((ref) async {
  final raw = await SharedPref().read('user');
  if (raw is Map<String, dynamic>) {
    return User.fromJson(raw);
  }
  if (raw is Map) {
    return User.fromJson(Map<String, dynamic>.from(raw));
  }
  return User.fromJson({});
});
