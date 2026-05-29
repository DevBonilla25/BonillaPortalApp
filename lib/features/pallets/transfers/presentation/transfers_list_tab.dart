import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/pallets/presentation/widgets/portal_session_prompt.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/features/pallets/transfers/domain/transfer.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_detail_page.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_list_notifier.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/widgets/transfer_list_tile.dart';

/// Pestaña «Transferencias» dentro del hub de pallets.
class TransfersListTab extends ConsumerStatefulWidget {
  const TransfersListTab({super.key});

  @override
  ConsumerState<TransfersListTab> createState() => TransfersListTabState();
}

class TransfersListTabState extends ConsumerState<TransfersListTab>
    with AutomaticKeepAliveClientMixin {
  final ScrollController scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final uid = ref.read(sessionUserProvider).value?.id ?? '';
    if (uid.isEmpty) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      ref.read(transfersListNotifierProvider(uid).notifier).loadMore();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }

  Future<void> refreshTransfers() async {
    final id = ref.read(sessionUserProvider).value?.id ?? '';
    if (id.isEmpty) return;
    await ref.read(transfersListNotifierProvider(id).notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final session = ref.watch(sessionUserProvider);

    return session.when(
      loading: () => Center(
        child: LoadingTextWidget(
          text: 'Cargando sesión...',
          fontSize: 18,
        ),
      ),
      error: (_, __) => const Center(child: Text('No se pudo cargar el usuario')),
      data: (user) {
        final id = user.id ?? '';
        if (id.isEmpty) {
          return const PortalSessionPrompt(
            message: 'Inicia sesión en el portal para ver tus transferencias.',
          );
        }

        final listState = ref.watch(transfersListNotifierProvider(id));
        final listNotifier = ref.read(transfersListNotifierProvider(id).notifier);

        if (listState.isLoading && listState.transfers.isEmpty) {
          return Center(
            child: LoadingTextWidget(
              text: 'Cargando tus transferencias...',
              fontSize: 18,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: listNotifier.refresh,
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _textFieldSearch(id, listNotifier)),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index < listState.transfers.length) {
                      return _buildTransferItem(
                        listState.transfers[index],
                        id,
                        listNotifier,
                      );
                    }
                    if (!listState.hasMoreData) return null;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: LoadingTextWidget(
                          text: 'Cargando tus transferencias...',
                          fontSize: 18,
                        ),
                      ),
                    );
                  },
                  childCount: listState.hasMoreData
                      ? listState.transfers.length + 1
                      : listState.transfers.length,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransferItem(
    Transfer transfer,
    String userId,
    TransfersListNotifier listNotifier,
  ) {
    return TransferListTile(
      transfer: transfer,
      onTap: () async {
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => TransfersDetailPage(transfer: transfer),
          ),
        );
        if (result == true && context.mounted) {
          await listNotifier.refresh();
        }
      },
    );
  }

  Widget _textFieldSearch(String userId, TransfersListNotifier notifier) {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: TextField(
        onChanged: notifier.onSearchTextChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_sharp,
            size: 25,
            color: MyColors.secondyColor,
          ),
          hintText: 'Buscar.. ',
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500]),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: MyColors.secondyColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: MyColors.secondyColor),
          ),
          contentPadding: const EdgeInsets.all(1),
        ),
      ),
    );
  }
}
