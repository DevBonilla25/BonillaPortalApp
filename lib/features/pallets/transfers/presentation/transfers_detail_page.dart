import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfer_detail_notifier.dart';
import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/core/domain/user.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:intl/intl.dart';

/// Detalle de una transferencia (MVVM + Riverpod).
class TransfersDetailPage extends ConsumerStatefulWidget {
  const TransfersDetailPage({super.key, required this.transfer});

  final Transfer transfer;

  @override
  ConsumerState<TransfersDetailPage> createState() =>
      _TransfersDetailPageState();
}

class _TransfersDetailPageState extends ConsumerState<TransfersDetailPage> {
  late final TextEditingController _obsCtrl;

  TransferDetailRouteArg get _arg => TransferDetailRouteArg(widget.transfer);

  @override
  void initState() {
    super.initState();
    _obsCtrl = TextEditingController(text: widget.transfer.observaciones ?? '');
  }

  @override
  void dispose() {
    _obsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(transferDetailProvider(_arg));
    final sessionAsync = ref.watch(sessionUserProvider);

    return Scaffold(
      backgroundColor: MyColors.secondyColor,
      body: SingleChildScrollView(
        child: Container(
          color: MyColors.secondyColor,
          child: Column(
            children: [
              _backAndTitle(),
              Container(
                height: MediaQuery.of(context).size.height * 0.805,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
                child: detailAsync.when(
                  loading: () => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LoadingTextWidget(
                          text: 'Detalle de Transferencia..',
                          fontSize: 18,
                        ),
                      ],
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $e'),
                    ),
                  ),
                  data: (transfer) => _cardInfoTransfer(transfer),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: MyColors.secondyColor,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        height: MediaQuery.of(context).size.height * 0.09,
        child: detailAsync.maybeWhen(
          data: (transfer) => sessionAsync.maybeWhen(
            data: (user) => _botonesDeProcesos(context, transfer, user),
            orElse: () => const SizedBox.shrink(),
          ),
          orElse: () => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _viewTransferPhoto(Transfer transfer) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: SizedBox(
        width: double.infinity,
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: FadeInImage(
            image: (transfer.foto != null && transfer.foto!.isNotEmpty)
                ? NetworkImage(transfer.foto!)
                : const AssetImage('assets/img/no-image.png'),
            fit: BoxFit.contain,
            fadeInDuration: const Duration(milliseconds: 50),
            placeholder: const AssetImage('assets/img/no-image.png'),
            imageErrorBuilder: (context, error, stackTrace) {
              return Image.asset(
                'assets/img/no-image.png',
                fit: BoxFit.contain,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _cardInfoTransfer(Transfer transfer) {
    final tieneImagen = transfer.foto?.isNotEmpty == true;
    final estado = (transfer.descEstado ?? '').trim().toLowerCase();
    final esReclamo = estado == 'por reclamar' || estado == 'reclamado';
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(30)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.35,
                      height: 100,
                      padding: const EdgeInsets.all(20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: FadeInImage(
                          image:
                              (transfer.fotoFile != null &&
                                  transfer.fotoFile!.isNotEmpty)
                              ? NetworkImage(transfer.fotoFile!)
                              : const AssetImage('assets/img/pallet.png'),
                          fit: BoxFit.contain,
                          fadeInDuration: const Duration(milliseconds: 50),
                          placeholder: const AssetImage(
                            'assets/img/pallet.png',
                          ),
                          imageErrorBuilder: (_, __, ___) => Image.asset(
                            'assets/img/pallet.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.zero,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextInfTransf(
                              'ID: ',
                              transfer.codigoInterno ?? '',
                              icon: Icons.tag,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Estado:',
                                  style: TextStyle(
                                    color: MyColors.secondyColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(child: _statusBadge(transfer)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (tieneImagen) ...[
                        _viewTransferPhoto(transfer),
                        const SizedBox(height: 10),
                      ],
                      _buildTextInfTransf(
                        esReclamo ? 'Reclama: ' : 'Envia: ',
                        transfer.nombreUserEnvia ?? '',
                        icon: Icons.person_outline,
                      ),
                      _buildDateText('Envío: ', transfer.fechaEnvio),
                      _buildTextInfTransf(
                        esReclamo ? 'Acepta: ' : 'Recibe: ',
                        transfer.nombreUserRecibe ??
                            transfer.idUserRecibe ??
                            '',
                        icon: Icons.person_outline,
                      ),
                      _buildDateText('Recibido: ', transfer.fechaRecibo),
                      _buildDateText('Rechazado: ', transfer.fechaRechazo),
                      _buildDateText('Anulado: ', transfer.fechaAnulado),
                      _buildTextInfTransf('Palets Transferidos: ', ''),
                      _listPalets(transfer.palets ?? []),
                      const SizedBox(height: 15),
                      _buildTextInfTransf('Observaciones: ', ''),
                      _textFieldObservaciones(transfer),
                      _standartPallet(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _alertConfirm(
    String title,
    String content,
    Future<void> Function() onConfirm,
    String textButton,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            content,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 15,
              wordSpacing: 1.5,
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: <Widget>[
            MaterialButton(
              color: MyColors.primarycolor,
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white),
              ),
            ),
            MaterialButton(
              color: MyColors.secondyColor,
              onPressed: () async {
                Navigator.pop(ctx);
                await onConfirm();
              },
              child: Text(
                textButton,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _botonesDeProcesos(
    BuildContext context,
    Transfer transfer,
    User user,
  ) {
    final tipoOperacion = transfer.descEstado == 'Por recibir'
        ? 'transferencia'
        : 'reclamo';
    final notifier = ref.read(transferDetailProvider(_arg).notifier);

    if (transfer.descEstado != 'Por recibir' &&
        transfer.descEstado != 'Por reclamar') {
      return Container();
    }

    if (transfer.idUserEnvia == user.id) {
      return MaterialButton(
        onPressed: () {
          _alertConfirm(
            'Confirmación',
            '¿Confirma anular esta $tipoOperacion?',
            () => notifier.anular(context, user, _obsCtrl.text, tipoOperacion),
            'Anular',
          );
        },
        color: Colors.red,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: const Center(
          child: Text('Anular', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    if (transfer.idUserRecibe == user.id ||
        (transfer.descEstado == 'Por reclamar' && _canResolveClaims(user))) {
      return Row(
        children: [
          Expanded(
            child: MaterialButton(
              onPressed: () {
                _alertConfirm(
                  'Confirmación',
                  '¿Confirma rechazar esta $tipoOperacion?',
                  () => notifier.reject(
                    context,
                    user,
                    _obsCtrl.text,
                    tipoOperacion,
                  ),
                  'Rechazar',
                );
              },
              color: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Center(
                child: Text('Rechazar', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: MaterialButton(
              onPressed: () {
                _alertConfirm(
                  'Confirmación',
                  '¿Confirma aceptar esta $tipoOperacion?',
                  () => notifier.accept(
                    context,
                    user,
                    _obsCtrl.text,
                    tipoOperacion,
                  ),
                  'Aceptar',
                );
              },
              color: Colors.green.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Center(
                child: Text('Aceptar', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ],
      );
    }

    return Container();
  }

  /// Administradores y supervisores revisan reclamos en la edición Pallets.
  /// El backend vuelve a validar el permiso al procesar la operación.
  bool _canResolveClaims(User user) {
    final roles = <String>{
      if ((user.rol ?? '').isNotEmpty) ...user.rol!.split(','),
      ...user.rolesList,
    }.map((role) => role.trim().toLowerCase());
    return roles.contains('admin') ||
        roles.contains('administrador') ||
        roles.contains('supervisor');
  }

  Widget _statusBadge(Transfer transfer) {
    return Container(
      constraints: const BoxConstraints(minHeight: 35),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      margin: const EdgeInsets.only(right: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: TransferDetailAsyncNotifier.colorForStatus(transfer.descEstado),
        borderRadius: BorderRadius.circular(7),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: Text(
          transfer.descEstado ?? '',
          maxLines: 2,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _listPalets(List<Pallet> pallets) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: pallets.length,
      itemBuilder: (context, index) {
        final pallet = pallets[index];
        return Container(
          padding: const EdgeInsets.all(2),
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5.0,
                spreadRadius: 2.0,
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              Text(
                '${index + 1}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(width: 8),
              Image.asset('assets/img/pallet.png', width: 20, height: 20),
              const SizedBox(width: 6),
              Expanded(child: Text(pallet.descripcion ?? '')),
              if (pallet.descEstadoDetalle?.isNotEmpty == true)
                Text(
                  pallet.descEstadoDetalle!,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              const SizedBox(width: 8),
              Icon(
                pallet.descEstadoDetalle == 'Rechazado'
                    ? Icons.cancel
                    : Icons.check_circle,
                color: pallet.descEstadoDetalle == 'Rechazado'
                    ? Colors.red
                    : Colors.green,
              ),
              const SizedBox(width: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _backAndTitle() {
    return SafeArea(
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 25,
            ),
          ),
          const Text(
            'Editar Transferencia',
            style: TextStyle(fontSize: 20, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildTextInfTransf(
    String title,
    String? description, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: MyColors.secondyColor),
            const SizedBox(width: 5),
          ],
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: title,
                    style: TextStyle(
                      color: MyColors.secondyColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  TextSpan(
                    text: description ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Color(0xff78828a),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateText(String title, DateTime? date) {
    if (date == null) {
      return const SizedBox.shrink();
    }
    final formattedDate = _formatDate(date);
    if (formattedDate == 'N/A') {
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.calendar_month, size: 17, color: MyColors.secondyColor),
          const SizedBox(width: 5),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: title,
                    style: TextStyle(
                      color: MyColors.secondyColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  TextSpan(
                    text: formattedDate,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Color(0xff78828a),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date.year == 1) {
      return 'N/A';
    }
    return DateFormat('dd \'de\' MMMM yyyy,  h:mm a').format(date.toLocal());
  }

  Widget _standartPallet() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Image.asset('assets/img/pallet.png', height: 17),
          const SizedBox(width: 7),
          const Text(
            'Transferencia Estándar',
            style: TextStyle(fontSize: 12, color: Colors.green),
          ),
        ],
      ),
    );
  }

  Widget _textFieldObservaciones(Transfer transfer) {
    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(10),
      child: TextField(
        controller: _obsCtrl,
        maxLines: 5,
        maxLength: 255,
        decoration: InputDecoration(
          filled: false,
          hintText: transfer.observaciones ?? '',
          hintStyle: const TextStyle(fontSize: 14, color: Colors.black),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(10),
          suffixIcon: Icon(Icons.description, color: MyColors.primarycolor),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: MyColors.secondyColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: MyColors.secondyColor),
          ),
        ),
      ),
    );
  }
}
