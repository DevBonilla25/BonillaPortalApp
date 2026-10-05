import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/session/portal_session.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/auth/presentation/auth_providers.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_list_notifier.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_list_notifier.dart';

/// Diálogo: credenciales del portal ASP.NET (pallets), distintas a logística Laravel.
Future<bool> showPortalLoginDialog(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => const _PortalLoginDialog(),
  );
  return ok ?? false;
}

class _PortalLoginDialog extends ConsumerStatefulWidget {
  const _PortalLoginDialog();

  @override
  ConsumerState<_PortalLoginDialog> createState() => _PortalLoginDialogState();
}

class _PortalLoginDialogState extends ConsumerState<_PortalLoginDialog> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String _error = '';

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (user.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Completa usuario y contraseña');
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final repo = ref.read(authRepositoryProvider);
      final attempt = await repo.tryLoginPortal(user, pass, '');
      if (!mounted) return;
      if (attempt.isSuccess && attempt.user != null) {
        await PortalSession.save(attempt.user!);
        // Las pestañas se mantienen vivas; se limpian sus cachés para que un
        // cambio de usuario nunca muestre pallets o transferencias anteriores.
        ref.invalidate(palletsListNotifierProvider);
        ref.invalidate(transfersListNotifierProvider);
        ref.invalidate(sessionUserProvider);
        if (!context.mounted) return;
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _loading = false;
        _error = attempt.errorMessage.isNotEmpty
            ? attempt.errorMessage
            : 'No se pudo iniciar sesión';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade900,
              Colors.orange.shade700,
              Colors.white,
            ],
            stops: const [0.0, 0.35, 0.35],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                children: [
                  Text(
                    'Acceso a Pallets',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Portal Bonilla (ASP.NET)',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: MyColors.secondyColor.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Usuario o correo y contraseña del módulo de pallets. '
                    'Pueden ser distintos a los de logística.',
                    style: TextStyle(
                      fontSize: 13,
                      color: MyColors.secondyColorOpacity,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _userCtrl,
                    enabled: !_loading,
                    style: TextStyle(color: MyColors.secondyColor),
                    decoration: InputDecoration(
                      labelText: 'Usuario o correo',
                      labelStyle: TextStyle(
                        color: MyColors.secondyColorOpacity,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: MyColors.primarycolor,
                          width: 2,
                        ),
                      ),
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: MyColors.primarycolor,
                      ),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    enabled: !_loading,
                    obscureText: _obscure,
                    style: TextStyle(color: MyColors.secondyColor),
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      labelStyle: TextStyle(
                        color: MyColors.secondyColorOpacity,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: MyColors.primarycolor,
                          width: 2,
                        ),
                      ),
                      prefixIcon: Icon(
                        Icons.lock_outline,
                        color: MyColors.primarycolor,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          color: MyColors.secondyColorOpacity,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _loading
                              ? null
                              : () => Navigator.of(context).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MyColors.secondyColor,
                            side: BorderSide(color: MyColors.outline),
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: MyColors.secondyColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Entrar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
