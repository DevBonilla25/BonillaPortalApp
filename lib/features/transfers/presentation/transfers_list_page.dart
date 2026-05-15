import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_list_notifier.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_providers.dart';
import 'package:bonilla_portal/features/transfers/domain/transfer.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_detail_page.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:intl/intl.dart';

/// Listado de transferencias del usuario (MVVM + Riverpod).
class TransfersListPage extends ConsumerStatefulWidget {
  const TransfersListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<TransfersListPage> createState() => _TransfersListPageState();
}

class _TransfersListPageState extends ConsumerState<TransfersListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final uid = ref.read(transfersSessionUserProvider).value?.id ?? '';
    if (uid.isEmpty) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(transfersListNotifierProvider(uid).notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(transfersSessionUserProvider);

    return session.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Tus Transferencias')),
        body: Center(
          child: LoadingTextWidget(
            text: 'Cargando sesión...',
            fontSize: 18,
          ),
        ),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Tus Transferencias')),
        body: const Center(child: Text('No se pudo cargar el usuario')),
      ),
      data: (user) {
        final id = user.id ?? '';
        if (id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tus Transferencias')),
            body: const Center(child: Text('Sesión no válida')),
          );
        }

        final listState = ref.watch(transfersListNotifierProvider(id));
        final listNotifier = ref.read(transfersListNotifierProvider(id).notifier);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tus Transferencias'),
          ),
          body: listState.isLoading && listState.transfers.isEmpty
              ? Center(
                  child: LoadingTextWidget(
                    text: 'Cargando tus transferencias...',
                    fontSize: 18,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: listNotifier.refresh,
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child: _textFieldSearch(id),
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: 0),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index < listState.transfers.length) {
                              final transfer = listState.transfers[index];
                              return _buildTransferItem(
                                transfer,
                                id,
                              );
                            }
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
                ),
        );
      },
    );
  }

  Widget _buildTransferItem(Transfer transfer, String userId) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          margin: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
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
              final listNotifier =
                  ref.read(transfersListNotifierProvider(userId).notifier);
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TransfersDetailPage(transfer: transfer),
                ),
              );
              if (result == true && context.mounted) {
                await listNotifier.refresh();
              }
            },
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 100,
                      width: 150,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: FadeInImage(
                          image: transfer.foto != null &&
                                  transfer.foto!.isNotEmpty
                              ? NetworkImage(transfer.foto!)
                              : const AssetImage('assets/img/no-image.png'),
                          fit: BoxFit.contain,
                          fadeInDuration: const Duration(milliseconds: 50),
                          placeholder:
                              const AssetImage('assets/img/no-image.png'),
                          imageErrorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/img/no-image.png',
                              fit: BoxFit.contain,
                            );
                          },
                        ),
                      ),
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.52,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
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
                ),
              ],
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
      return Container();
    }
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

  String _formatDate(DateTime date) {
    if (date == DateTime(1, 1, 1)) {
      return 'N/A';
    }
    return DateFormat('dd \'de\' MMMM yyyy,  h:mm a').format(date);
  }

  Widget _textFieldSearch(String userId) {
    final notifier = ref.read(transfersListNotifierProvider(userId).notifier);
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: TextField(
        onChanged: notifier.onSearchTextChanged,
        decoration: InputDecoration(
          filled: false,
          fillColor: Colors.white,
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
