import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';

/// Usuario en sesión (preferencias). Fuente única para features del portal.
final sessionUserProvider = FutureProvider<User>((ref) async {
  final raw = await SharedPref().read('user');
  if (raw is Map<String, dynamic>) {
    return User.fromJson(raw);
  }
  if (raw is Map) {
    return User.fromJson(Map<String, dynamic>.from(raw));
  }
  return User.fromJson({});
});
