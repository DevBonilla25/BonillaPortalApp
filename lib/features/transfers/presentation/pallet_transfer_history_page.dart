import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_list_notifier.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/transfers/domain/transfer.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_detail_page.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:intl/intl.dart';

/// Histórico de transferencias del palet seleccionado (Riverpod + repositorio de transferencias).
class PalletTransferHistoryPage extends ConsumerWidget {
  const PalletTransferHistoryPage({super.key, this.pallet});

  final Pallet? pallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palletId = pallet?.id ?? '';

    if (palletId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Histórico de transferencias')),
        body: const Center(
          child: Text('No hay un palet seleccionado.'),
        ),
      );
    }

    final history = ref.watch(palletTransferHistoryProvider(palletId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de transferencias'),
      ),
      body: Column(
        children: [
          _textTitle('Pallet:   ', pallet?.descripcion ?? ''),
          Expanded(
            child: history.when(
              loading: () => Center(
                child: LoadingTextWidget(
                  text: 'Cargando Historial del Pallet..',
                  fontSize: 18,
                ),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return Center(
                    child: NoDataWidget(
                      text: 'No tienes historial de transferencias',
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(palletTransferHistoryProvider(palletId));
                    await ref.read(
                      palletTransferHistoryProvider(palletId).future,
                    );
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      return _PalletTransferTile(
                        transfer: list[index],
                        palletId: palletId,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _textTitle(String title, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: title,
              style: TextStyle(
                color: MyColors.secondyColor,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            TextSpan(
              text: description,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 19,
                color: Color(0xff78828a),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PalletTransferTile extends ConsumerWidget {
  const _PalletTransferTile({
    required this.transfer,
    required this.palletId,
  });

  final Transfer transfer;
  final String palletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.symmetric(vertical: 15),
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
            onTap: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TransfersDetailPage(transfer: transfer),
                ),
              );
              if (result == true && context.mounted) {
                ref.invalidate(palletTransferHistoryProvider(palletId));
              }
            },
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 100,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: FadeInImage(
                          image: (transfer.fotoFile != null &&
                                  transfer.fotoFile!.isNotEmpty)
                              ? NetworkImage(transfer.fotoFile!)
                              : const AssetImage('assets/img/no-image.png'),
                          fit: BoxFit.contain,
                          fadeInDuration: const Duration(milliseconds: 50),
                          placeholder:
                              const AssetImage('assets/img/no-image.png'),
                          imageErrorBuilder: (_, __, ___) {
                            return Image.asset(
                              'assets/img/no-image.png',
                              fit: BoxFit.contain,
                            );
                          },
                        ),
                      ),
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.56,
                      padding: const EdgeInsets.all(7),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTextInfTransf(
                            'ID: ',
                            transfer.codigoInterno ?? '',
                          ),
                          Row(
                            children: [
                              _buildTextInfTransf('Estado:     ', ''),
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.all(6),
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
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextInfTransf(
                        'Envia: ',
                        transfer.nombreUserEnvia ?? '',
                      ),
                      _buildDateText('Fecha Envío: ', transfer.fechaEnvio),
                      _buildTextInfTransf(
                        'Recibe: ',
                        transfer.nombreUserRecibe,
                      ),
                      _buildDateText('Recibido: ', transfer.fechaRecibo),
                      _buildDateText('Rechazado: ', transfer.fechaRechazo),
                      _buildDateText('Anulado: ', transfer.fechaAnulado),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextInfTransf(String title, String? description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Padding(padding: const EdgeInsets.only(right: 5), child: Icon( Icons.person, size: 17, color: MyColors.secondyColor,),),
          RichText(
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
        ],
      ),
    );
  }

  Widget _buildDateText(String title, DateTime? date) {
    if (date == null) {
      return Container();
    }
    final formattedDate = _formatDate(date);
    if (formattedDate == 'N/A') {
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Padding(padding: const EdgeInsets.only(right: 5), child: Icon( Icons.calendar_month, size: 17, color: MyColors.secondyColor,),),
          RichText(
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
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date == DateTime(1, 1, 1)) {
      return 'N/A';
    }
    return DateFormat('dd \'de\' MMMM yyyy,  h:mm a').format(date);
  }
}
