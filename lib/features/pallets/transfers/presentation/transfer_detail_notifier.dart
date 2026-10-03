import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_list_notifier.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/main.dart' show pushNotificationsProvider;
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/features/auth/data/users_provider.dart';

/// Clave estable para [transferDetailProvider] (por `id` de la transferencia).
@immutable
class TransferDetailRouteArg {
  const TransferDetailRouteArg(this.transfer);

  final Transfer transfer;

  String get id => transfer.id ?? '';

  @override
  bool operator ==(Object other) =>
      other is TransferDetailRouteArg &&
      (id.isNotEmpty ? other.id == id : identical(other.transfer, transfer));

  @override
  int get hashCode => id.isNotEmpty ? id.hashCode : identityHashCode(transfer);
}

Transfer _mergeTransferDetail(Transfer seed, Transfer? api) {
  final copy = Transfer.fromJson(seed.toJson());
  if (api?.palets != null && api!.palets!.isNotEmpty) {
    copy.palets = api.palets;
  }
  return copy;
}

/// Carga el detalle (palets desde API) y ejecuta aceptar / rechazar / anular.
class TransferDetailAsyncNotifier
    extends AutoDisposeFamilyAsyncNotifier<Transfer, TransferDetailRouteArg> {
  @override
  Future<Transfer> build(TransferDetailRouteArg arg) async {
    final id = arg.id;
    if (id.isEmpty) return arg.transfer;
    final repo = ref.read(transfersRepositoryProvider);
    final full = await repo.getTransferById(id);
    return _mergeTransferDetail(arg.transfer, full);
  }

  void _sendNotification(
    User sessionUser,
    Transfer transfer,
    String token,
    String estado,
    String tipoOperacion,
  ) {
    final data = <String, dynamic>{
      'click_action': 'FLUTTER_NOTIFICATION_CLICK',
    };
    final titulo = tipoOperacion == 'transferencia'
        ? 'Transferencia $estado'
        : 'Reclamo $estado';
    final mensaje = tipoOperacion == 'transferencia'
        ? '${sessionUser.nombres} ${sessionUser.apellidos} ha $estado su transferencia de palets con código: ${transfer.codigoInterno}'
        : '${sessionUser.nombres} ${sessionUser.apellidos} ha $estado su reclamo de palets con código: ${transfer.codigoInterno}';
    pushNotificationsProvider.sendMessage(token, data, titulo, mensaje);
  }

  Future<void> _processTransfer(
    BuildContext context,
    Transfer transfer,
    User sessionUser,
    String estado,
    String tipoOperacion,
    String observaciones,
  ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    final usersProvider = UsersProvider();
    String? tokenUsuario;
    if (tipoOperacion == 'transferencia' || tipoOperacion == 'reclamo') {
      final userEnvia = await usersProvider.getUserById(
        transfer.idUserEnvia ?? '',
      );
      tokenUsuario = userEnvia.firebaseToken;
    } else {
      final userRecibe = await usersProvider.getUserById(
        transfer.idUserRecibe ?? '',
      );
      tokenUsuario = userRecibe.firebaseToken;
    }

    try {
      final response = await ref
          .read(transfersRepositoryProvider)
          .processTransfer(
            transfer.id ?? '',
            sessionUser.id ?? '',
            estado,
            observaciones,
          );

      if (context.mounted) Navigator.pop(context);
      if (!context.mounted) return;

      if (response.success == true) {
        await pushNotificationsProvider.initPushNotifications();
        if (estado == 'aceptar') {
          Fluttertoast.showToast(msg: '$tipoOperacion Aceptada con éxito.');
          if (tokenUsuario != null && tokenUsuario.isNotEmpty) {
            _sendNotification(
              sessionUser,
              transfer,
              tokenUsuario,
              'aceptado',
              tipoOperacion,
            );
          }
        } else if (estado == 'rechazar') {
          Fluttertoast.showToast(msg: '$tipoOperacion Rechazada con éxito.');
          if (tokenUsuario != null && tokenUsuario.isNotEmpty) {
            _sendNotification(
              sessionUser,
              transfer,
              tokenUsuario,
              'rechazado',
              tipoOperacion,
            );
          }
        }
        if (context.mounted) Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message ?? 'Error al procesar la $tipoOperacion.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) Navigator.pop(context);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> accept(
    BuildContext context,
    User sessionUser,
    String observaciones,
    String tipoOperacion,
  ) async {
    final transfer = await future;
    if (!context.mounted) return;
    await _processTransfer(
      context,
      transfer,
      sessionUser,
      'aceptar',
      tipoOperacion,
      observaciones,
    );
  }

  Future<void> reject(
    BuildContext context,
    User sessionUser,
    String observaciones,
    String tipoOperacion,
  ) async {
    final transfer = await future;
    if (!context.mounted) return;
    await _processTransfer(
      context,
      transfer,
      sessionUser,
      'rechazar',
      tipoOperacion,
      observaciones,
    );
  }

  Future<void> anular(
    BuildContext context,
    User sessionUser,
    String observaciones,
    String tipoOperacion,
  ) async {
    final transfer = await future;
    if (!context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    final usersProvider = UsersProvider();
    final tokenUsuario = tipoOperacion == 'transferencia'
        ? (await usersProvider.getUserById(
            transfer.idUserRecibe ?? '',
          )).firebaseToken
        : (await usersProvider.getUserById(
            transfer.idUserEnvia ?? '',
          )).firebaseToken;

    try {
      final response = await ref
          .read(transfersRepositoryProvider)
          .anularTransfer(
            transfer.id ?? '',
            sessionUser.id ?? '',
            observaciones,
          );

      if (context.mounted) Navigator.pop(context);
      if (!context.mounted) return;

      if (response.success == true) {
        await pushNotificationsProvider.initPushNotifications();
        Fluttertoast.showToast(msg: '$tipoOperacion anulada con éxito.');
        if (tokenUsuario != null && tokenUsuario.isNotEmpty) {
          _sendNotification(
            sessionUser,
            transfer,
            tokenUsuario,
            'anulado',
            tipoOperacion,
          );
        }
        if (context.mounted) Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message ?? 'Error al anular la $tipoOperacion.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) Navigator.pop(context);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  static Color colorForStatus(String? status) =>
      TransfersListNotifier.colorForStatus(status);
}

final transferDetailProvider = AsyncNotifierProvider.autoDispose
    .family<TransferDetailAsyncNotifier, Transfer, TransferDetailRouteArg>(
      TransferDetailAsyncNotifier.new,
    );
