import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/auth/presentation/portal_login_dialog.dart';

/// Mensaje y botón para iniciar sesión ASP.NET (pallets / transferencias).
class PortalSessionPrompt extends ConsumerWidget {
  const PortalSessionPrompt({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: MyColors.secondyColor),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final ok = await showPortalLoginDialog(context);
                if (!ok || !context.mounted) return;
                ref.invalidate(sessionUserProvider);
              },
              style: FilledButton.styleFrom(backgroundColor: MyColors.primarycolor),
              child: const Text('Iniciar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
