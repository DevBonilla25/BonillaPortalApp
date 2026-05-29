import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/session/portal_session.dart';

/// Usuario de sesión portal ASP.NET (pallets / transferencias).
final sessionUserProvider = FutureProvider<User>((ref) async {
  final user = await PortalSession.readUser();
  return user ?? User.fromJson({});
});
