import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_auth_repository.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_repository.dart';

// ── Dio base (sin token) — usado solo por LogisticsAuthRepository ────────

final _logisticsBaseDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiLogistics,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (code) => code != null,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

// ── Auth repository ──────────────────────────────────────────────────────

final logisticsSessionExpiredProvider = StateProvider<bool>((ref) => false);

final logisticsAuthRepositoryProvider = Provider<LogisticsAuthRepository>((ref) {
  return LogisticsAuthRepository(dio: ref.watch(_logisticsBaseDioProvider));
});

// ── Dio autenticado (con Bearer token) — usado por LogisticsRepository ──

final logisticsDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiLogistics,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (code) => code != null,
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await ref.read(logisticsAuthRepositoryProvider).readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) async {
        if (response.statusCode == 401) {
          await SharedPref().clearAllSessions();
          ref.read(logisticsSessionExpiredProvider.notifier).state = true;
        }
        handler.next(response);
      },
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

// ── Repository de tickets ────────────────────────────────────────────────

final logisticsRepositoryProvider = Provider<LogisticsRepository>((ref) {
  return LogisticsRepository(dio: ref.watch(logisticsDioProvider));
});

final logisticsTicketsRefreshSignalProvider = StateProvider<int>((ref) => 0);

// ── Sesión: usuario logístico actual ─────────────────────────────────────

final logisticsSessionUserProvider = FutureProvider<User>((ref) async {
  final authRepo = ref.watch(logisticsAuthRepositoryProvider);
  final user = await authRepo.me();
  if (user != null) return user;

  final cached = await authRepo.readCachedUser();
  if (cached != null && (cached.id ?? '').isNotEmpty) return cached;

  return User.fromJson({});
});

/// Filtro por rol (chofer, auxiliar, bodega). Desactivado temporalmente.
bool isLogisticsRole(String? role) {
  return true;
}
