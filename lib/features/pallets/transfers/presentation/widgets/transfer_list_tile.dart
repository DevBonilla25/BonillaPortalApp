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
    this.margin = const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
    this.imageWidth = 150,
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

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: margin,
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
                        height: 100,
                        width: imageWidth,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: FadeInImage(
                            image: url != null
                                ? NetworkImage(url)
                                : const AssetImage('assets/img/no-image.png'),
                            fit: BoxFit.cover,
                            fadeInDuration: const Duration(milliseconds: 50),
                            placeholder:
                                const AssetImage('assets/img/no-image.png'),
                            imageErrorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/img/no-image.png',
                                fit: BoxFit.cover,
                              );
                            },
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
                            ),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _buildTextInfTransf('Estado: ', ''),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: TransfersListNotifier.colorForStatus(
                                      transfer.descEstado,
                                    ),
                                  ),
                                  child: Text(
                                    transfer.descEstado ?? '',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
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
                        'Envia Usuario: ',
                        transfer.nombreUserEnvia ?? '',
                      ),
                      _buildDateText('Fecha Envío: ', transfer.fechaEnvio),
                      _buildTextInfTransf(
                        'Recibe Usuario: ',
                        transfer.nombreUserRecibe ?? '',
                      ),
                      _buildDateText('Fecha Recibido: ', transfer.fechaRecibo),
                      _buildDateText('Fecha Rechazado: ', transfer.fechaRechazo),
                      _buildDateText('Fecha Anulado: ', transfer.fechaAnulado),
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

  Widget _buildTextInfTransf(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
    );
  }

  static String _formatDate(DateTime date) {
    if (date == DateTime(1, 1, 1)) {
      return 'N/A';
    }
    return DateFormat('dd \'de\' MMMM yyyy,  h:mm a').format(date);
  }
}
