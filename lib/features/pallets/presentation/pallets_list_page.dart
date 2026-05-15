
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_list_notifier.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_providers.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/utils.dart';

import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/features/transfers/presentation/pallet_transfer_history_page.dart';

class PalletsListPage extends ConsumerStatefulWidget {
  const PalletsListPage({Key? key}) : super(key: key);

  @override
  ConsumerState<PalletsListPage> createState() => _PalletsListPageState();
}

class _PalletsListPageState extends ConsumerState<PalletsListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final uid = ref.read(palletsSessionUserProvider).value?.id ?? '';
    if (uid.isEmpty) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(palletsListNotifierProvider(uid).notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(palletsSessionUserProvider);

    return session.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Pallets')),
        body: Center(
          child: LoadingTextWidget(
            text: 'Cargando sesión...',
            fontSize: 18,
          ),
        ),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Pallets')),
        body: const Center(child: Text('No se pudo cargar el usuario')),
      ),
      data: (user) {
        final id = user.id ?? '';
        if (id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Pallets')),
            body: const Center(child: Text('Sesión no válida')),
          );
        }

        final listState = ref.watch(palletsListNotifierProvider(id));
        final listNotifier = ref.read(palletsListNotifierProvider(id).notifier);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pallets'),
            actions: [
              IconButton(
                onPressed: () async {
                  final result =
                      await Navigator.pushNamed(context, 'transfers/create');
                  if (result == true && context.mounted) {
                    await listNotifier.refreshPallets();
                  }
                },
                icon: const Icon(Icons.swap_horiz),
                iconSize: 34,
                tooltip: 'Transferir palet',
              ),
              if (user.rol != 'Cliente')
                IconButton(
                  onPressed: () async {
                    final result =
                        await Navigator.pushNamed(context, 'reclame/create');
                    if (result == true && context.mounted) {
                      await listNotifier.refreshPallets();
                    }
                  },
                  icon: const Icon(Icons.note_add),
                  iconSize: 24,
                  tooltip: 'Reclamar palet',
                ),
            ],
          ),
          body: listState.isLoading && listState.pallet.isEmpty
              ? Center(
                  child: LoadingTextWidget(
                    text: 'Cargando tus palets...',
                    fontSize: 18,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: listNotifier.refreshPallets,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: _textFieldSearchPallet(
                          listState,
                          listNotifier,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: _textCualquiera('Mis Pallets', 18),
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: 10),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index < listState.pallet.length) {
                              final pallet = listState.pallet[index];
                              return _buildPalletItem(pallet);
                            }
                            if (listState.hasMoreData) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: LoadingTextWidget(
                                    text: 'Cargando tus palets...',
                                    fontSize: 18,
                                  ),
                                ),
                              );
                            }
                            return null;
                          },
                          childCount: listState.pallet.length < 10 ||
                                  !listState.hasMoreData
                              ? listState.pallet.length
                              : listState.pallet.length + 1,
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildPalletItem(Pallet pallet) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8.0,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: ListTile(
            leading: Image.asset('assets/img/pallet.png', width: 30, height: 30),
            title: Text(pallet.descripcion ?? ''),
            trailing: Container(
              height: MediaQuery.of(context).size.height * 0.05,
              width: MediaQuery.of(context).size.width * 0.30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: PalletsListNotifier.colorForStatus(
                  pallet.descEstado ?? '',
                ),
              ),
              child: Center(
                child: Text(
                  pallet.descEstado ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PalletTransferHistoryPage(pallet: pallet),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _textFieldSearchPallet(
    PalletsListUiState listState,
    PalletsListNotifier listNotifier,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      width: MediaQuery.of(context).size.width * 1,
      child: TextField(
        controller: _searchController,
        onChanged: listNotifier.onSearchTextChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_sharp,
            size: 25,
            color: MyColors.secondyColor,
          ),
          suffixIcon: listState.searchTerm.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  color: MyColors.primarycolor,
                  onPressed: () {
                    _searchController.clear();
                    listNotifier.clearSearch();
                  },
                )
              : null,
          hintText: 'Buscar pallets.. ',
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500]),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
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

  Widget _textCualquiera(String textApp, double fontSize) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            textApp,
            textAlign: TextAlign.center,
            style: SafeGoogleFont(
              'Plus Jakarta Sans',
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.09,
              color: MyColors.primarycolor,
            ),
          ),
        ],
      ),
    );
  }
}
