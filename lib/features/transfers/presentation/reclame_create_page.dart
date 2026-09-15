import 'package:bonilla_portal/features/transfers/presentation/reclame_create_notifier.dart';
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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(reclameCreateNotifierProvider);
    final notifier = ref.read(reclameCreateNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Crear Reclamo')),
      body: vm.isLoading && vm.pallet.isEmpty && vm.user != null
          ? const Center(child: CircularProgressIndicator())
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (vm.isSearchExpanded) {
                  notifier.clearSearch();
                }
              },
              child: Stack(
                children: [
                  CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            children: [
                              _searchBar(context, vm, notifier),
                              _textCualquiera('Pallets a Reclamar', 16),
                              _selectedPaletDisplay(vm, notifier),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (vm.isSearchExpanded)
                    _paletListOverlay(context, vm, notifier),
                ],
              ),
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
          height: vm.isSearchExpanded ? 80 : 50,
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

  Widget _paletListOverlay(
    BuildContext context,
    ReclameCreateUiState vm,
    ReclameCreateNotifier notifier,
  ) {
    final filteredPalets = notifier.filteredPaletsForOverlay();
    final isLoading = vm.isLoading;
    final errorMessage = vm.errorMessage;

    return Positioned(
      top: 100,
      left: 10,
      right: 10,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.35,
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
                itemCount: filteredPalets.length,
                itemBuilder: (context, index) {
                  final pallet = filteredPalets[index];
                  final estado = pallet.descEstado ?? '';
                  final esPropio = pallet.applicationUserId == vm.user?.id;
                  final disponible =
                      !esPropio &&
                      (estado == 'Disponible' ||
                          estado == 'Reclamado' ||
                          estado == 'En transferencia');
                  return ListTile(
                    title: Text(
                      pallet.descripcion ?? '',
                      style: TextStyle(color: MyColors.secondyColor),
                    ),
                    subtitle: Text(
                      esPropio
                          ? 'Este pallet ya está bajo tu custodia'
                          : estado,
                    ),
                    enabled: disponible,
                    trailing: disponible
                        ? const Icon(Icons.add_circle_outline)
                        : const Icon(Icons.block, color: Colors.grey),
                    onTap: disponible
                        ? () {
                            notifier.selectPalet(
                              pallet.id ?? '',
                              pallet.descripcion ?? '',
                            );
                          }
                        : null,
                  );
                },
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
            ? 'Reclamo creado con éxito.'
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
