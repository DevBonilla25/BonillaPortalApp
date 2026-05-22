import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/network/portal_dio_provider.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/pallets/transfers/data/transfers_repository.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';

final transfersRepositoryProvider = Provider<TransfersRepository>((ref) {
  return TransfersRepository(dio: ref.watch(portalDioProvider));
});

/// Alias de compatibilidad; preferir [sessionUserProvider].
final transfersSessionUserProvider = sessionUserProvider;

/// Alias de compatibilidad; preferir [portalDioProvider].
@Deprecated('Usa portalDioProvider')
final transfersDioProvider = portalDioProvider;

/// Historial de transferencias asociadas a un palet (`GetTransferByPallet`).
final palletTransferHistoryProvider =
    FutureProvider.family<List<Transfer>, String>((ref, palletId) async {
  if (palletId.isEmpty) return [];
  final repo = ref.watch(transfersRepositoryProvider);
  return repo.getTransferByPallet(palletId);
});
