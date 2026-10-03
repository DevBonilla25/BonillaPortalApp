import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/session/session_user_provider.dart';
import 'package:bonilla_portal/features/pallets/presentation/widgets/portal_session_prompt.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/utils.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_list_notifier.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallet_detail_page.dart';

/// Pestaña «Mis pallets» dentro del hub de pallets.
class PalletsListTab extends ConsumerStatefulWidget {
  const PalletsListTab({super.key});

  @override
  ConsumerState<PalletsListTab> createState() => PalletsListTabState();
}

class PalletsListTabState extends ConsumerState<PalletsListTab>
    with AutomaticKeepAliveClientMixin {
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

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
      ref.read(palletsListNotifierProvider(uid).notifier).loadMore();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  /// Refresca el listado (p. ej. tras crear una transferencia desde el hub).
  Future<void> refreshPallets() async {
    final id = ref.read(sessionUserProvider).value?.id ?? '';
    if (id.isEmpty) return;
    await ref.read(palletsListNotifierProvider(id).notifier).refreshPallets();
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
            message: 'Inicia sesión en el portal para ver tus pallets.',
          );
        }

        final listState = ref.watch(palletsListNotifierProvider(id));
        final listNotifier = ref.read(palletsListNotifierProvider(id).notifier);

        if (listState.isLoading && listState.pallet.isEmpty) {
          return Center(
            child: LoadingTextWidget(
              text: 'Cargando tus palets...',
              fontSize: 18,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: listNotifier.refreshPallets,
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              //  const SliverToBoxAdapter(child: SizedBox(height: 10)),
              SliverToBoxAdapter(
                child: _textFieldSearchPallet(listState, listNotifier),
              ),
              SliverToBoxAdapter(
                child: _textCualquiera('${user.nombres} -  Mis Pallets ', 18),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index < listState.pallet.length) {
                      return _buildPalletItem(listState.pallet[index]);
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
                  childCount: listState.pallet.length < 10 || !listState.hasMoreData
                      ? listState.pallet.length
                      : listState.pallet.length + 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPalletItem(Pallet pallet) {
    return Column(
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width,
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
              height: MediaQuery.sizeOf(context).height * 0.05,
              width: MediaQuery.sizeOf(context).width * 0.30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: PalletsListNotifier.colorForStatus(
                  pallet.descEstado ?? '',
                ),
              ),
              child: Center(
                child: Text(
                  pallet.descEstado ?? '',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => PalletDetailPage(pallet: pallet),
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
      margin: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      width: MediaQuery.sizeOf(context).width,
      child: TextField(
        controller: searchController,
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
                    searchController.clear();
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
      child: Text(
        textApp,
        style: SafeGoogleFont(
          'Plus Jakarta Sans',
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.09,
          color: MyColors.primarycolor,
        ),
      ),
    );
  }
}
