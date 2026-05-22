import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_detail_page.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/widgets/transfer_list_tile.dart';

/// Histórico de transferencias del palet seleccionado.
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
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final transfer = list[index];
                      return TransferListTile(
                        transfer: transfer,
                        margin: const EdgeInsets.symmetric(vertical: 15),
                        imageWidth: 120,
                        onTap: () async {
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  TransfersDetailPage(transfer: transfer),
                            ),
                          );
                          if (result == true && context.mounted) {
                            ref.invalidate(
                              palletTransferHistoryProvider(palletId),
                            );
                          }
                        },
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
