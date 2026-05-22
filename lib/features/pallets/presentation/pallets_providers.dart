import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/network/portal_dio_provider.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/pallets/data/pallets_repository.dart';

final palletsRepositoryProvider = Provider<PalletsRepository>((ref) {
  return PalletsRepository(dio: ref.watch(portalDioProvider));
});

/// Alias de compatibilidad; preferir [sessionUserProvider].
final palletsSessionUserProvider = sessionUserProvider;

/// Alias de compatibilidad; preferir [portalDioProvider].
@Deprecated('Usa portalDioProvider')
final palletsDioProvider = portalDioProvider;
