import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/network/environment.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/features/logistics/data/logistics_repository.dart';

final logisticsDioProvider = Provider<Dio>((ref) {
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

final logisticsRepositoryProvider = Provider<LogisticsRepository>((ref) {
  return LogisticsRepository(dio: ref.watch(logisticsDioProvider));
});

final logisticsSessionUserProvider = FutureProvider<User>((ref) async {
  final raw = await SharedPref().read('user');
  if (raw is Map<String, dynamic>) {
    return User.fromJson(raw);
  }
  if (raw is Map) {
    return User.fromJson(Map<String, dynamic>.from(raw));
  }
  return User.fromJson({});
});

/// Filtro por rol (chofer, auxiliar, bodega). Desactivado en el drawer del home;
/// reactivar cuando el backend entregue roles logísticos consistentes.
bool isLogisticsRole(String? role) {
  return true;
  // final normalized = (role ?? '').toLowerCase();
  // return normalized.contains('chofer') ||
  //     normalized.contains('driver') ||
  //     normalized.contains('auxiliar') ||
  //     normalized.contains('bodega') ||
  //     normalized.contains('log');
}
