import 'dart:io';

import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_create_notifier.dart';
import 'package:bonilla_portal/features/pallets/domain/pallet.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/my_snackbar.dart';
import 'package:bonilla_portal/core/utils/utils.dart';
import 'package:bonilla_portal/core/widgets/loading_text_widget.dart';
import 'package:bonilla_portal/core/widgets/no_data_widget.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

/// Pantalla «Nueva transferencia» (MVVM + Riverpod).
class TransfersCreatePage extends ConsumerStatefulWidget {
  const TransfersCreatePage({Key? key}) : super(key: key);

  @override
  ConsumerState<TransfersCreatePage> createState() => _TransfersCreatePageState();
}

class _TransfersCreatePageState extends ConsumerState<TransfersCreatePage> {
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(transfersCreateNotifierProvider);
    final notifier = ref.read(transfersCreateNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Transferencia'),
      ),
      body: vm.palletsLoading && vm.pallet.isEmpty && vm.user != null
          ? const Center(child: CircularProgressIndicator())
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (vm.isSearchExpanded) {
                  notifier.closeSearchOverlay();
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
                              if (vm.selectedUserId.isNotEmpty)
                                _selectedUserDisplay(vm),
                              const SizedBox(height: 20),
                              _addPaletPhoto(context, vm, notifier),
                              const SizedBox(height: 20),
                              _textCualquiera('Selecciona Pallets a Transferir', 16),
                            ],
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index < vm.pallet.length) {
                              final pallet = vm.pallet[index];
                              return _checkboxSelectorPallets(
                                context,
                                pallet,
                                notifier,
                              );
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
                          },
                          childCount: vm.pallet.length + (vm.palletsLoading ? 1 : 0),
                        ),
                      ),
                    ],
                  ),
                  if (vm.isSearchExpanded) _userListOverlay(context, vm, notifier),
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
            _buttonTransfer(context, vm, notifier),
          ],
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

  Widget _userListOverlay(
    BuildContext context,
    TransfersCreateUiState vm,
    TransfersCreateNotifier notifier,
  ) {
    final filtered = notifier.filteredUsers();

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
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
        ),
        child: vm.usersLoading
            ? Center(
                child: LoadingTextWidget(text: 'Cargando usuarios...', fontSize: 18),
              )
            : vm.errorMessage.isNotEmpty
                ? Center(child: NoDataWidget(text: vm.errorMessage))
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
      ),
    );
  }

  Widget _selectedUserDisplay(TransfersCreateUiState vm) {
    final idx = vm.users.indexWhere((u) => u.id == vm.selectedUserId);
    if (idx == -1) return const SizedBox.shrink();
    final selectedUser = vm.users[idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _textCualquiera('Usuario a enviar:', 16),
        Text(
          '${selectedUser.razonSocial ?? ''} - ${selectedUser.nombres ?? ''} ${selectedUser.apellidos ?? ''} - (${selectedUser.rol ?? ''})',
          style: TextStyle(color: MyColors.secondyColor, fontSize: 15),
        ),
        const SizedBox(height: 12),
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
                  child: Image.file(
                    File(vm.imagePath!),
                    fit: BoxFit.cover,
                  ),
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
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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

  void _showImagePickerDialog(BuildContext context, TransfersCreateNotifier notifier) {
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
            leading: Image.asset('assets/img/pallet.png', width: 30, height: 30),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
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
          style: const TextStyle(color: Colors.black45, fontSize: 15, wordSpacing: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          MaterialButton(
            color: MyColors.primarycolor,
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white)),
          ),
          MaterialButton(
            color: MyColors.secondyColor,
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
            },
            child: Text(textButton, style: const TextStyle(color: Colors.white)),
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
          if (vm.selectedUserId.isEmpty ||
              vm.pallet.where((p) => p.isSelected == true).isEmpty) {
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
        child: const Text('Transferir', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _submitTransfer(BuildContext context, TransfersCreateNotifier notifier) async {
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
      final success = await notifier.submitTransfer();
      if (!context.mounted) return;
      Navigator.of(context).pop();

      if (success) {
        Fluttertoast.showToast(msg: 'Transferencia creada con éxito');
        notifier.sendNotificationToReceiver();
        _returnAfterTransferCreated(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al crear la transferencia. Inténtalo de nuevo.'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error durante el envío: $e')),
      );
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
