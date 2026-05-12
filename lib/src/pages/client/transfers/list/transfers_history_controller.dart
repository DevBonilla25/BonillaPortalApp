import 'dart:async';

import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:bonilla_portal/src/provider/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/transfers_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import '../../../../models/pallet.dart';
import '../detail/transfers_detail_page.dart';

class TransfersHistoryController with ChangeNotifier {

  BuildContext context;
  SharedPref _sharedPref = new SharedPref();
  GlobalKey<ScaffoldState> key = new GlobalKey<ScaffoldState>();
  Function refresh;
  User user;

  Transfer transfer;
  Pallet pallet;
  List<String> status = ['PAGADO', 'DESPACHADO', 'EN CAMINO', 'ENTREGADO'];
  TransfersProvider _transfersProvider = new TransfersProvider();
  UsersProvider _usersProvider = new UsersProvider();
  StreamController<String> streamController = StreamController();
  TextEditingController _searchController = new TextEditingController();

  Timer searchOnStoppedTyping;

  String searchTerm = '';
  bool isUpdated;

  List<Transfer> transfers = [];
  bool isLoading = false;
  int currentPage = 1;
  bool hasMoreData = true;

  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user'));
    _transfersProvider.init(context, user);
    _usersProvider.init(context);
    refreshTransfers();
    loadTransfers(); // Cargar la primera página de datos
    //refresh();
  }

  //Recibe el ID del pallet para luego utilizarlo
  void setPalletId(Pallet pallet) {
    this.pallet = pallet;
    refresh();
  }

  Future<List<Transfer>> getHistoryByPallet() async {
    if (pallet.id == null) {
      throw Exception('Pallet ID no está definido');
    }
    return await _transfersProvider.getTransferByPallet(pallet.id);
  }

  void openBottomSheet(Transfer transfer) {
    showMaterialModalBottomSheet(
        context: context,
        builder: (context) => TransfersDetailPage(transfer: transfer)
    );
  }

  void onChangeText(String text) {
    const duration = Duration(milliseconds:800); // set the duration that you want call search() after that.
    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping.cancel();
      refresh();
    }

    searchOnStoppedTyping = Timer(duration, () {
      searchTerm = text;
      refresh();
      // getProducts(idCategory, text)
      print('TEXTO COMPLETO $text');
    });
  }

  // Esta función se llama cuando se realiza el gesto de pull-to-refresh
  Future<void> refreshTransfers() async {
    // Llama a la función para obtener los pallets de nuevo
    transfers = [];
    currentPage = 1;
    hasMoreData = true;
    await loadTransfers();
    notifyListeners();
    //await loadTransfers();
    //refresh();
  }

  Future<void> loadTransfers() async {
    // Si ya se está cargando algo o si no hay más datos, no hacer nada
    if (isLoading || !hasMoreData) {
      print('Carga de datos omitida: isLoading = $isLoading, hasMoreData = $hasMoreData');
      return;
    }

    isLoading = true;
    notifyListeners();

    print('Cargando página: $currentPage');
    try {
      List<Transfer> newTransfers = await _transfersProvider.getTransfersByUser(user.id, page: currentPage);

      // Si no se recibieron datos, asumimos que no hay más datos para cargar
      if (newTransfers.isEmpty) {
        hasMoreData = false;
      } else {
        currentPage++;
        transfers.addAll(newTransfers);
      }
    } catch (e) {
      print('Error al cargar transferencias: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }






  /*
  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user'));
    _transfersProvider.init(context, user);
    _usersProvider.init(context);
    await loadTransfers(); // Cargar la primera página de datos
    refresh();
    //resetData();
    //await loadTransfers();
    //refresh();
  }


/*
  void resetData() {
    transfers = [];
    currentPage = 1;
    hasMoreData = true;
    notifyListeners();
  }


 */

  void updateTransfer(Transfer updatedTransfer) {
    int index = transfers.indexWhere((transfer) => transfer.id == updatedTransfer.id);
    if (index != -1) {
      transfers[index] = updatedTransfer;
      notifyListeners();
    }
  }
   */



  Future<List<Transfer>> getTransfers(String searchTerm) async {
    if (searchTerm.isEmpty) {
      return await _transfersProvider.getTransfersByUser(user.id);
    }
    else {
      return await _transfersProvider.getTransfersByUserAndName(user.id, searchTerm);
    }
  }

  /*
  Future<List<Transfer>> getHistoryByPallet(String id) async {
    return await _transfersProvider.getTransferByPallet(pallet.id)
  }

   */


  void logout() {
    //_sharedPref.logout(context, user.id);
  }

  void goToCategoryCreate() {
    Navigator.pushNamed(context, 'restaurant/categories/create');
  }

  void goToProductCreate() {
    Navigator.pushNamed(context, 'restaurant/products/create');
  }

  void openDrawer() {
    key.currentState.openDrawer();
  }

  void goToRoles() {
    Navigator.pushNamedAndRemoveUntil(context, 'roles', (route) => false);
  }

  Color getColorForStatus(String status) {
    switch (status) {
      case 'Por recibir':
        return Colors.grey;
      case 'Recibido':
        return Colors.green;
      case 'Anulado':
        return Colors.orangeAccent;
      case 'Rechazado':
        return Colors.red;
      case 'Disponible':
        return Colors.green;
      case 'En transferencia':
        return Colors.red;
      case 'Reclamado':
        return Colors.green;
      default:
        return Colors.grey; // Color por defecto si el estado no coincide con ninguno
    }
  }



}