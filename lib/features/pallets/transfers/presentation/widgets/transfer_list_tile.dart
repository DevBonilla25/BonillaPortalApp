import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_list_notifier.dart';

/// Tarjeta reutilizable para listados de transferencias (global o por pallet).
class TransferListTile extends StatelessWidget {
  const TransferListTile({
    super.key,
    required this.transfer,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    this.imageWidth = 130,
  });

  final Transfer transfer;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final double imageWidth;

  static String? imageUrlFor(Transfer transfer) {
    final foto = transfer.foto;
    if (foto != null && foto.isNotEmpty) return foto;
    final fotoFile = transfer.fotoFile;
    if (fotoFile != null && fotoFile.isNotEmpty) return fotoFile;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrlFor(transfer);
    final estado = (transfer.descEstado ?? '').trim().toLowerCase();
    final esReclamo = estado == 'por reclamar' || estado == 'reclamado';

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: margin,
          //  padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 70,
                        width: imageWidth,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: url == null
                              ? Image.asset(
                                  'assets/img/no-image.png',
                                  fit: BoxFit.contain,
                                )
                              : Image.network(
                                  url,
                                  fit: BoxFit.contain,
                                  loadingBuilder: (context, child, progress) =>
                                      progress == null
                                      ? child
                                      : const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                  errorBuilder: (_, __, ___) => Image.asset(
                                    'assets/img/no-image.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextInfTransf(
                              'ID: ',
                              transfer.codigoInterno ?? '',
                              //  icon: Icons.tag,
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
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color:
                                          TransfersListNotifier.colorForStatus(
                                            transfer.descEstado,
                                          ),
                                    ),
                                    child: Text(
                                      transfer.descEstado ?? '',
                                      maxLines: 2,
                                      softWrap: true,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextInfTransf(
                        esReclamo ? 'Reclama: ' : 'Envia: ',
                        transfer.nombreUserEnvia ?? '',
                        icon: Icons.person_outline,
                      ),
                      _buildDateText('Envío: ', transfer.fechaEnvio),
                      _buildTextInfTransf(
                        esReclamo ? 'Acepta: ' : 'Recibe: ',
                        transfer.nombreUserRecibe ?? '',
                        icon: Icons.person_outline,
                      ),
                      _buildDateText('Recibido: ', transfer.fechaRecibo),
                      _buildDateText('Rechazado: ', transfer.fechaRechazo),
                      _buildDateText('Anulado: ', transfer.fechaAnulado),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextInfTransf(
    String title,
    String description, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
                    text: description,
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
    if (date == null) return const SizedBox.shrink();
    final formattedDate = _formatDate(date);
    if (formattedDate == 'N/A') {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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

  static String _formatDate(DateTime date) {
    if (date.year == 1) {
      return 'N/A';
    }
    return DateFormat('dd \'de\' MMMM yyyy,  h:mm a').format(date.toLocal());
  }
}
