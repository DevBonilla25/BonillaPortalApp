import 'dart:async';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/pallets_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import '../../transfers/list/pallet_transfers_history_page.dart';
import '../detail/pallets_detail_page.dart';


class PalletsListController with ChangeNotifier {
  BuildContext context;
  GlobalKey<ScaffoldState> key = GlobalKey<ScaffoldState>();
  Function refresh;
  final PalletsProvider _palletsProvider = PalletsProvider();
  User user;
  final SharedPref _sharedPref = SharedPref();
  List<Pallet> pallet = [];
  String palletDescripcion = '';
  int radioValue = 0;

  bool isCreated;

  Map<String, dynamic> dataIsCreated;
  bool isSearching = false; // Nueva bandera para saber si estamos buscando

  String searchTerm = '';
  Timer searchOnStoppedTyping;
  bool isLoading = false; // Para indicar si se están cargando datos
  int currentPage = 1; // Página actual para la paginación
  bool hasMoreData = true; // Para saber si hay más datos por cargar

  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user'));
    _palletsProvider.init(context, user);
    refreshPallets();
    //resetData();
    // Cargar la primera página de datos
    await loadPallets();
    refresh();

  }

// Función para manejar el cambio de texto en el buscador
  void onChangeText(String text) {
    const duration = Duration(milliseconds: 800); // Esperar 800ms antes de ejecutar la búsqueda
    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping.cancel(); // Cancelar el temporizador anterior si ya estaba corriendo
    }

    searchOnStoppedTyping = Timer(duration, () {
      searchTerm = text; // Actualizar el término de búsqueda
      currentPage = 1; // Reiniciar la página a 1 cuando se realiza una búsqueda
      hasMoreData = true; // Permitir cargar más datos si hay más
      pallet.clear(); // Limpiar la lista de pallets cuando se busca algo nuevo
      if (searchTerm.isEmpty) {
        loadPallets(); // Si no hay término de búsqueda, cargar todos los pallets
      } else {
        loadPallets(searchTerm: searchTerm); // Cargar pallets con el término de búsqueda
      }
    });
  }

// Función para limpiar el campo de búsqueda y recargar la lista completa
  void clearSearch() {
    searchTerm = ''; // Limpiar el término de búsqueda
    currentPage = 1; // Reiniciar la página a 1
    hasMoreData = true; // Permitir cargar más datos si hay más
    pallet.clear(); // Limpiar la lista actual de pallets
    loadPallets(); // Cargar todos los pallets sin filtro
    notifyListeners(); // Actualizar la interfaz
  }

  // Función para cargar pallets con paginación o búsqueda
  Future<void> loadPallets({String searchTerm = ''}) async {
    if (isLoading || (!hasMoreData && !isSearching)) return; // Evitar cargas duplicadas si ya se está cargando o no hay más datos, excepto si estamos buscando

    isLoading = true; // Inicia el estado de carga
    notifyListeners(); // Notificar cambios para actualizar la UI

    try {
      List<Pallet> newPallets = await _palletsProvider.getPaletsByUser(
        user.id,
        searchTerm: searchTerm,
        page: currentPage,
        pageSize: 10, // Solo se usa para paginación
      );

      if (isSearching) {
        // Si estamos buscando, no hacemos paginación
        pallet.clear(); // Limpiar la lista actual
        pallet.addAll(newPallets); // Agregar los resultados de la búsqueda
        hasMoreData = false; // Detener la carga progresiva durante la búsqueda
      } else {
        // Si no estamos buscando, estamos en modo de paginación
        if (newPallets.isEmpty) {
          hasMoreData = false; // No más datos por cargar
        } else {
          currentPage++; // Incrementar la página para la próxima carga
          pallet.addAll(newPallets); // Agregar los nuevos pallets a la lista existente
        }
      }
    } catch (e) {
      print('Error al cargar pallets: $e');
    } finally {
      isLoading = false; // Termina el estado de carga
      notifyListeners(); // Actualizar la UI una vez que la carga termina
    }
  }

  // Función para refrescar los pallets (por ejemplo, en pull-to-refresh)
  Future<void> refreshPallets() async {
    currentPage = 1;
    hasMoreData = true;
    pallet.clear(); // Limpiar la lista de pallets antes de refrescar
    await loadPallets(); // Volver a cargar con el término actual (o sin búsqueda)
    refresh();
  }

  /*
  void resetData() {
    transfers = [];
    currentPage = 1;
    hasMoreData = true;
    notifyListeners();
  }

   */

  void goToTransfersCreatePage() async {
    final result = await Navigator.pushNamed(context, 'transfers/create');
    // Si el resultado es true, entonces recargamos la lista de pallets
    if (result == true) {
      await refreshPallets();  // Recargar la lista de pallets después de la transferencia exitosa
    }
  }

  void goToReclameCreatePage() async {
    final result = await Navigator.pushNamed(context, 'reclame/create');
    // Si el resultado es true, entonces recargamos la lista de pallets
    if (result == true) {
      await refreshPallets();  // Recargar la lista de pallets después de la transferencia exitosa
    }
  }



/*
  // Esta función se llama cuando se realiza el gesto de pull-to-refresh
  Future<void> refreshPallets() async {
    // Llama a la función para obtener los pallets de nuevo
    await getPallets();
    refresh();
  }


  Future<List<Pallet>> getPallets() async {
    try {
      pallet = await _palletsProvider.getPaletsByUser(user.id);

      if (pallet == null || pallet.isEmpty) {
        print('No se encontraron palets.');
        return [];
      }

      // Verifica si hay un palet previamente guardado y selecciona el índice
      Map<String, dynamic> savedPalletJson = await _sharedPref.read('pallet') ?? {};

      // Imprimir la lista de palets para verificar que se reciben correctamente
      print('Respuesta del Controlador: ${pallet.map((p) => p.descripcion).toList()}');

      // Guardar la lista de pallets en SharedPreferences
      _sharedPref.save('pallets', pallet.map((p) => p.toJson()).toList());
      print('Pallets guardados en SharedPreferences: ${pallet.map((p) => p.toJson()).toList()}');

      //Fluttertoast.showToast(msg: 'Pallet agregado para transferir');

      /*
      if (savedPalletJson.isNotEmpty) {
        Pallet a = Pallet.fromJson(savedPalletJson);
        int index = pallet.indexWhere((ad) => ad.id == a.id);

        if (index != -1) {
          radioValue = index;
        }

        print('SE GUARDO LA DIRECCION: ${a.toJson()}');
      }

       */

      return pallet;
    } catch (e) {
      print('Error obteniendo los palets: $e');
      return [];
    }
  }

  void goToTransfersCreatePage() async {
    final result = await Navigator.pushNamed(context, 'transfers/create');
    // Si el resultado es true, entonces recargamos la lista de pallets
    if (result == true) {
      await refreshPallets();  // Recargar la lista de pallets después de la transferencia exitosa
    }
  }



*/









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


  void logout() {
    _sharedPref.logout(context);
  }

  void openDrawer() {
    key.currentState.openDrawer();
  }

  void goToUpdatePage() {
    Navigator.pushNamed(context, 'client/update');
  }

  void goToHomePage() {
    Navigator.pushNamed(context, 'home');
  }

  void goToCategoriesClientPage() {
    Navigator.pushNamed(context, 'client/categories/list');
  }

  void goToOrderCreatePage() {
    Navigator.pushNamed(context, 'client/orders/list');
  }

  void goToPalletTransfersHistoryPage(Pallet pallet) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => PalletTransfersHistoryPage(pallet: pallet)
      ),
    );
  }


  void goToRoles() {
    Navigator.pushNamedAndRemoveUntil(context, 'roles', (route) => false);
  }

}