import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/transfers/data/transfers_repository.dart';
import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/features/transfers/domain/transfer.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';

/// Cliente HTTP del portal para el módulo de transferencias (misma base que pallets/auth).
final transfersDioProvider = Provider<Dio>((ref) {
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

final transfersRepositoryProvider = Provider<TransfersRepository>((ref) {
  return TransfersRepository(dio: ref.watch(transfersDioProvider));
});

/// Usuario en sesión (preferencias) para pantallas del módulo transferencias.
final transfersSessionUserProvider = FutureProvider<User>((ref) async {
  final raw = await SharedPref().read('user');
  if (raw is Map<String, dynamic>) {
    return User.fromJson(raw);
  }
  if (raw is Map) {
    return User.fromJson(Map<String, dynamic>.from(raw));
  }
  return User.fromJson({});
});

/// Historial de transferencias asociadas a un palet (`GetTransferByPallet`).
final palletTransferHistoryProvider =
    FutureProvider.family<List<Transfer>, String>((ref, palletId) async {
  if (palletId.isEmpty) return [];
  final repo = ref.watch(transfersRepositoryProvider);
  return repo.getTransferByPallet(palletId);
});
