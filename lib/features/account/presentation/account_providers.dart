import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/account/data/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository();
});
