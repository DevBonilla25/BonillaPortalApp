import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

/// Sesión del usuario para el dashboard — delega al provider de logística
/// que llama a GET /api/v1/auth/me y mantiene la sesión actualizada.
final dashboardSessionUserProvider = FutureProvider<User>((ref) async {
  return ref.watch(logisticsSessionUserProvider.future);
});
