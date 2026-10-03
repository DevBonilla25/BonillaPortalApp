import 'package:bonilla_portal/features/pallets/transfers/presentation/reclame_create_notifier.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/my_snackbar.dart';
import 'package:bonilla_portal/core/utils/utils.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Crear reclamo (MVVM + Riverpod).
class ReclameCreatePage extends ConsumerStatefulWidget {
  const ReclameCreatePage({Key? key}) : super(key: key);

  @override
  ConsumerState<ReclameCreatePage> createState() => _ReclameCreatePageState();
}

class _ReclameCreatePageState extends ConsumerState<ReclameCreatePage> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _resultsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _resultsScrollController.addListener(_onResultsScroll);
  }

  void _onResultsScroll() {
    if (!_resultsScrollController.hasClients) return;
    final position = _resultsScrollController.position;
    if (position.pixels >= position.maxScrollExtent - 100) {
      ref.read(reclameCreateNotifierProvider.notifier).loadMore();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final n = ref.read(reclameCreateNotifierProvider.notifier);
      final s = ref.read(reclameCreateNotifierProvider);
      if (!s.isLoading) {
        n.loadPallets();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _resultsScrollController.removeListener(_onResultsScroll);
    _scrollController.dispose();
    _resultsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(reclameCreateNotifierProvider);
    final notifier = ref.read(reclameCreateNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Crear Reclamo')),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  _searchBar(context, vm, notifier),
                  if (vm.isSearchExpanded)
                    _paletListDropdown(context, vm, notifier),
                  _textCualquiera('Pallets a Reclamar', 16),
                  _selectedPaletDisplay(vm, notifier),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(15),
        height: MediaQuery.of(context).size.height * 0.1,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buttonCancel(context),
            _buttonReclamar(context, vm, notifier),
          ],
        ),
      ),
    );
  }

  Widget _searchBar(
    BuildContext context,
    ReclameCreateUiState vm,
    ReclameCreateNotifier notifier,
  ) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: GestureDetector(
        onTap: () {
          notifier.toggleSearchExpanded();
          Future.delayed(const Duration(milliseconds: 200), () {
            if (!context.mounted) return;
            FocusScope.of(context).requestFocus(notifier.focusNode);
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: vm.isSearchExpanded ? 50 : 60,
          child: TextField(
            onChanged: notifier.onSearchTextChanged,
            focusNode: notifier.focusNode,
            enabled: vm.isSearchExpanded,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              suffixIcon: vm.searchTerm.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      color: MyColors.primarycolor,
                      onPressed: notifier.clearSearch,
                    )
                  : null,
              labelText: 'Buscar Palets',
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.all(5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paletListDropdown(
    BuildContext context,
    ReclameCreateUiState vm,
    ReclameCreateNotifier notifier,
  ) {
    final filteredPalets = notifier.filteredPaletsForOverlay();
    final isLoading = vm.isLoading;
    final errorMessage = vm.errorMessage;

    return Container(
      height: MediaQuery.of(context).size.height * 0.35,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 2),
        ],
      ),
      child: isLoading && filteredPalets.isEmpty
          ? Center(
              child: LoadingTextWidget(
                text: 'Cargando palets...',
                fontSize: 18,
              ),
            )
          : errorMessage.isNotEmpty
          ? Center(child: NoDataWidget(text: errorMessage))
          : filteredPalets.isEmpty
          ? const Center(
              child: Text(
                'No se encontraron pallets.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              controller: _resultsScrollController,
              itemCount: filteredPalets.length + (vm.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == filteredPalets.length) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final pallet = filteredPalets[index];
                final estado = pallet.descEstado ?? '';
                final esPropio = pallet.applicationUserId == vm.user?.id;
                return ListTile(
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          pallet.descripcion ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: MyColors.secondyColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _estadoBadge(estado),
                    ],
                  ),
                  subtitle: esPropio
                      ? const Text('Este pallet ya esta asignado a ti')
                      : null,
                  enabled: !esPropio,
                  onTap: esPropio
                      ? null
                      : () {
                          notifier.selectPalet(
                            pallet.id ?? '',
                            pallet.descripcion ?? '',
                          );
                        },
                );
              },
            ),
    );
  }

  Widget _estadoBadge(String estado) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 130),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: MyColors.primarycolor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          estado,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: MyColors.primarycolor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _selectedPaletDisplay(
    ReclameCreateUiState vm,
    ReclameCreateNotifier notifier,
  ) {
    final selectedPalets = vm.selectedPalets;

    if (selectedPalets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: selectedPalets.length,
          itemBuilder: (context, index) {
            final pallet = selectedPalets[index];
            return Column(
              children: [
                Row(
                  children: [
                    Image.asset('assets/img/pallet.png', width: 25, height: 25),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        pallet.descripcion ?? '',
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          notifier.removeSelectedPalet(pallet.id ?? ''),
                    ),
                  ],
                ),
                const Divider(height: 1),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _textCualquiera(String textApp, double fontSize) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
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

  Widget _buttonCancel(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.42,
      child: MaterialButton(
        height: 50,
        onPressed: () => Navigator.pop(context),
        color: MyColors.primarycolor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: const Center(
          child: Text('Cancelar', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  void _alertConfirm(
    BuildContext context,
    String title,
    String content,
    VoidCallback onConfirm,
    String textButton,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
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
          actions: [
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
              onPressed: () {
                Navigator.pop(ctx);
                onConfirm();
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

  Widget _buttonReclamar(
    BuildContext context,
    ReclameCreateUiState vm,
    ReclameCreateNotifier notifier,
  ) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.42,
      child: MaterialButton(
        height: 50,
        onPressed: () {
          if (vm.selectedPalets.isEmpty) {
            MySnackbar.show(
              context,
              'Para generar el reclamo, seleccione al menos un pallet',
            );
            return;
          }
          _alertConfirm(
            context,
            'Confirmación',
            '¿Confirmar reclamo?',
            () => _submitReclamo(context, notifier),
            'Si',
          );
        },
        color: MyColors.secondyColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: const Text('Reclamar', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _submitReclamo(
    BuildContext context,
    ReclameCreateNotifier notifier,
  ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Center(
        child: CircularProgressIndicator(
          backgroundColor: MyColors.primarycolor,
          valueColor: AlwaysStoppedAnimation<Color>(MyColors.secondyColor),
          strokeWidth: 8,
        ),
      ),
    );

    try {
      final result = await notifier.submitReclamo();
      if (!context.mounted) return;
      Navigator.of(context).pop();

      Fluttertoast.showToast(
        msg: result.message.isEmpty
            ? 'Reclamo creado con éxito'
            : result.message,
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
