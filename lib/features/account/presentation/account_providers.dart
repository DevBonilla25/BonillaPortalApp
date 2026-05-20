import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/account/data/account_repository.dart';
import 'package:bonilla_portal/features/auth/presentation/auth_providers.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(authRepository: ref.watch(authRepositoryProvider));
});
