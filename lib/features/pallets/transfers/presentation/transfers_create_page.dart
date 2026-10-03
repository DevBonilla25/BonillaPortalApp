import 'dart:io';

import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_create_notifier.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/my_snackbar.dart';
import 'package:bonilla_portal/core/utils/utils.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

/// Pantalla «Nueva transferencia» (MVVM + Riverpod).
class TransfersCreatePage extends ConsumerStatefulWidget {
  const TransfersCreatePage({Key? key}) : super(key: key);

  @override
  ConsumerState<TransfersCreatePage> createState() =>
      _TransfersCreatePageState();
}

class _TransfersCreatePageState extends ConsumerState<TransfersCreatePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _palletSearchController = TextEditingController();
  bool _showEvidence = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final vm = ref.read(transfersCreateNotifierProvider);
      final n = ref.read(transfersCreateNotifierProvider.notifier);
      if (!vm.palletsLoading) {
        n.loadPalletsById();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _palletSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(transfersCreateNotifierProvider);
    final notifier = ref.read(transfersCreateNotifierProvider.notifier);
    final useAdvancedPalletSelection = vm.useAdvancedPalletSelection;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Transferencia')),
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
                    _userListDropdown(context, vm, notifier),
                  if (vm.selectedUserId.isNotEmpty)
                    _selectedRecipientDisplay(vm),
                  _sectionTitle(
                    useAdvancedPalletSelection
                        ? 'Busca y selecciona pallets'
                        : 'Selecciona pallets',
                  ),
                  if (useAdvancedPalletSelection) ...[
                    _palletSearchField(vm, notifier),
                    const SizedBox(height: 10),
                    _selectedPalletsList(vm, notifier),
                    const SizedBox(height: 10),
                    _textCualquiera('Resultados', 16),
                  ],
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (index < vm.pallet.length) {
                final pallet = vm.pallet[index];
                return _checkboxSelectorPallets(context, pallet, notifier);
              }
              if (vm.palletsLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              return const SizedBox.shrink();
            }, childCount: vm.pallet.length + (vm.palletsLoading ? 1 : 0)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: _evidenceSection(context, vm, notifier),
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
            _buttonTransfer(context, vm, notifier),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(
          text,
          style: TextStyle(
            color: MyColors.primarycolor,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _searchBar(
    BuildContext context,
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: () {
          if (!vm.isSearchExpanded) {
            notifier.toggleSearchExpanded();
          }
          Future.delayed(const Duration(milliseconds: 200), () {
            if (!context.mounted) return;
            FocusScope.of(context).requestFocus(notifier.focusNode);
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: vm.isSearchExpanded ? 50 : 60,
          child: TextField(
            focusNode: notifier.focusNode,
            enabled: vm.isSearchExpanded,
            decoration: const InputDecoration(
              labelText: 'Selecciona un Usuario',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
              contentPadding: EdgeInsets.all(5),
            ),
            onChanged: notifier.updateSearchQuery,
          ),
        ),
      ),
    );
  }

  Widget _selectedRecipientDisplay(TransfersCreateUiState vm) {
    final index = vm.users.indexWhere((user) => user.id == vm.selectedUserId);
    if (index < 0) return const SizedBox.shrink();
    final selected = vm.users[index];
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          //  '${selected.razonSocial ?? ''} - '
          '${selected.nombres ?? ''} ${selected.apellidos ?? ''} '
          '- (${selected.rol ?? ''})',
          style: TextStyle(
            color: MyColors.secondyColor,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _userListDropdown(
    BuildContext context,
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    final filtered = notifier.filteredUsers();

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
      child: vm.usersLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.errorMessage.isNotEmpty
          ? Center(child: Text(vm.errorMessage))
          : filtered.isEmpty
          ? const Center(
              child: Text(
                'No se encontraron usuarios.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final user = filtered[index];
                return ListTile(
                  title: Text(
                    '${user.nombres} ${user.apellidos}',
                    style: TextStyle(color: MyColors.secondyColor),
                  ),
                  subtitle: Text('${user.razonSocial} - ${user.rol}'),
                  onTap: () => notifier.selectUser(user),
                );
              },
            ),
    );
  }

  Widget _selectedPalletsList(
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    if (vm.selectedPallets.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _textCualquiera(
          'Pallets seleccionados (${vm.selectedPallets.length})',
          15,
        ),
        ...vm.selectedPallets.indexed.map((entry) {
          final index = entry.$1;
          final pallet = entry.$2;
          return ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            minVerticalPadding: 0,
            visualDensity: const VisualDensity(horizontal: -2, vertical: -4),
            leading: SizedBox(
              width: 48,
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: Text(
                      '${index + 1}.',
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Image.asset('assets/img/pallet.png', width: 22, height: 22),
                ],
              ),
            ),
            title: Text(
              pallet.descripcion ?? '',
              style: const TextStyle(fontSize: 14),
            ),
            trailing: IconButton(
              tooltip: 'Quitar pallet',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 21,
              ),
              onPressed: () => notifier.handleCheckboxChange(false, pallet),
            ),
          );
        }),
      ],
    );
  }

  Widget _evidenceSection(
    BuildContext context,
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    final expanded = _showEvidence || vm.imagePath?.isNotEmpty == true;
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: Icon(
            Icons.photo_camera_outlined,
            color: MyColors.secondyColor,
          ),
          title: const Text('3. Evidencia opcional'),
          //  subtitle: const Text('Añade una fotografía si existe una novedad'),
          trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          onTap: () => setState(() => _showEvidence = !_showEvidence),
        ),
        const SizedBox(height: 10),
        if (expanded) _addPaletPhoto(context, vm, notifier),
      ],
    );
  }

  Widget _addPaletPhoto(
    BuildContext context,
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    return InkWell(
      onTap: () => _showImagePickerDialog(context, notifier),
      child: DottedBorder(
        dashPattern: const [15, 5],
        color: MyColors.outline,
        strokeWidth: 2,
        borderType: BorderType.RRect,
        radius: const Radius.circular(10),
        child: SizedBox(
          width: double.infinity,
          height: 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (vm.imagePath != null && vm.imagePath!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(File(vm.imagePath!), fit: BoxFit.cover),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(Icons.photo, size: 65, color: Colors.grey),
                      Text(
                        'Añadir foto del Pallet',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Siempre y cuando existan novedades'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImagePickerDialog(
    BuildContext context,
    TransfersCreateNotifier notifier,
  ) {
    final style = ElevatedButton.styleFrom(
      backgroundColor: MyColors.secondyColor,
      foregroundColor: Colors.white,
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Selecciona una imagen',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          ElevatedButton(
            style: style,
            onPressed: () => notifier.pickImage(ImageSource.gallery, ctx),
            child: const Text('GALERIA'),
          ),
          ElevatedButton(
            style: style,
            onPressed: () => notifier.pickImage(ImageSource.camera, ctx),
            child: const Text('CAMARA'),
          ),
        ],
      ),
    );
  }

  Widget _checkboxSelectorPallets(
    BuildContext context,
    Pallet pallet,
    TransfersCreateNotifier notifier,
  ) {
    if (pallet.descEstado != 'Disponible' && pallet.descEstado != 'Reclamado') {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: ListTile(
            leading: Image.asset(
              'assets/img/pallet.png',
              width: 30,
              height: 30,
            ),
            title: Text(pallet.descripcion ?? ''),
            trailing: Checkbox(
              activeColor: Colors.green,
              value: pallet.isSelected,
              onChanged: (value) {
                notifier.handleCheckboxChange(value ?? false, pallet);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _palletSearchField(
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    return TextField(
      controller: _palletSearchController,
      onChanged: notifier.onPalletSearchChanged,
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.search_sharp,
          size: 25,
          color: MyColors.secondyColor,
        ),
        suffixIcon: vm.palletSearchTerm.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpiar búsqueda',
                icon: const Icon(Icons.close),
                color: MyColors.primarycolor,
                onPressed: () {
                  _palletSearchController.clear();
                  notifier.clearPalletSearch();
                },
              ),
        hintText: 'Buscar pallets...',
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
              color: MyColors.secondyColor,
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
      builder: (ctx) => AlertDialog(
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
      ),
    );
  }

  Widget _buttonTransfer(
    BuildContext context,
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.42,
      child: MaterialButton(
        height: 50,
        onPressed: () {
          if (vm.selectedUserId.isEmpty || vm.selectedPallets.isEmpty) {
            MySnackbar.show(
              context,
              'Para generar la transferencia, seleccione un usuario y al menos un pallet',
            );
            return;
          }
          _alertConfirm(
            context,
            'Confirmación',
            '¿Confirmar transferencia?',
            () => _submitTransfer(context, notifier),
            'Si',
          );
        },
        color: MyColors.secondyColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        child: Text(
          vm.selectedPallets.isEmpty
              ? 'Transferir'
              : 'Transferir ${vm.selectedPallets.length}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _submitTransfer(
    BuildContext context,
    TransfersCreateNotifier notifier,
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
      final result = await notifier.submitTransfer();
      if (!context.mounted) return;
      Navigator.of(context).pop();

      Fluttertoast.showToast(
        msg: result.message.isEmpty
            ? 'Transferencia creada con éxito'
            : result.message,
      );
      notifier.sendNotificationToReceiver();
      _returnAfterTransferCreated(context);
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  /// Vuelve al hub en pestaña Transferencias (o hace pop con `true` si el hub está debajo).
  void _returnAfterTransferCreated(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(true);
      return;
    }
    navigator.pushNamedAndRemoveUntil(
      PalletsHubRoutes.hubTransfers,
      (route) => route.isFirst,
    );
  }
}
