import 'dart:async';
import 'dart:convert';
import 'package:bonilla_portal/main.dart';
import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:flutter/cupertino.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/transfers_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../../provider/pallets_provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../../utils/my_colors.dart';



class ReclameCreateController with ChangeNotifier {

  BuildContext context;
  Function refresh;
  List<User> users = [];
  List<Pallet> pallet = [];
  List<Pallet> selectedPalets = []; // Lista de pallets seleccionados

  final PalletsProvider _palletsProvider = PalletsProvider();
  final TransfersProvider _transfersProvider = TransfersProvider();
  User user;

  String userName = '';


  // Agrega esta variable para controlar si está enviando la transferencia
  String searchQuery = '';
  String selectedUserId;
  String selectedUserName;
  String selectedUserLastName;
  String selectedUserToken;
  String tokenUserEnvia;


  String selectedPaletDescription = '';
  String selectedPaletId;

  bool isSearchExpanded = false; // Controla si el buscador está expandido
  bool isLoading = false; // Para indicar si se están cargando datos
  int currentPage = 1; // Página actual para la paginación
  bool hasMoreData = true; // Para saber si hay más datos por cargar
  bool isSearching = false; // Nueva bandera para saber si estamos buscando
  String searchTerm = '';
  Timer searchOnStoppedTyping;

  // IMAGENES
  PickedFile pickedFile;
  File imageFile;

  FocusNode focusNode = FocusNode(); // Controlar el enfoque del TextField
  String errorMessage;      // Almacena el mensaje de error
  ConnectivityResult _connectionStatus = ConnectivityResult.none;
  final Connectivity _connectivity = Connectivity();


  final SharedPref _sharedPref =  SharedPref();

  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user'));
    _palletsProvider.init(context, user);
    // Cargar la primera página de datos
    await loadPallets();
    refresh();
    await pushNotificationsProvider.initPushNotifications();

    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      _connectionStatus = result;
      if (_connectionStatus != ConnectivityResult.none) {
        loadPallets();
      }
    });



  }

  void sendNotification(String tokenUserRecibe) {
    Map<String, dynamic> data = {
      'click_action': 'FLUTTER_NOTIFICATION_CLICK',
    };

    // Llama al método sendMessage del PushNotificationsProvider
    pushNotificationsProvider.sendMessage(
        tokenUserRecibe,
        data,
        'Has recibido una nueva transferencia',
        '${user.nombres} ${user.apellidos} te ha realizado una transferencia de palets'
      //'Has recibido una nueva transferencia'
    );
    print('Enviando notificación a token: $tokenUserRecibe');

  }

  void enviarReclamo() async {
    // Mostrar indicador de carga mientras se envía el reclamo
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(
            backgroundColor: MyColors.primarycolor,
            valueColor: AlwaysStoppedAnimation(MyColors.secondyColor),
            strokeWidth: 8,
          ),
        );
      },
    );

    // Construir el objeto `Transfer` para enviar el reclamo
    Transfer transfer = Transfer(
      codigoInterno: DateTime.now().toString(),
      fechaEnvio: DateTime.now(),
      idUserEnvia: user.id,
      nombreUserEnvia: "${user.nombres} ${user.apellidos}",
      estado: "Por reclamar",
      palets: selectedPalets, // Pallets seleccionados para el reclamo
      jsonPalets: jsonEncode(selectedPalets.map((p) => int.parse(p.id)).toList()),
    );

    print('Palets seleccionados para el reclamo: ${transfer.jsonPalets}');

    try {
      // Enviar el reclamo utilizando el proveedor correspondiente
      bool success = await _transfersProvider.createReclamo(transfer);
      Navigator.of(context).pop(); // Cerrar el indicador de carga

      if (success) {
        Fluttertoast.showToast(msg: 'Reclamo creado con éxito');
        Navigator.of(context).pop(true); // Redirigir a la pantalla anterior
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear el reclamo. Inténtalo de nuevo.')),
        );
      }
    } catch (e) {
      Navigator.of(context).pop(); // Cerrar el indicador de carga en caso de error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error durante el envío: $e')),
      );
    }
  }



  void back() {
    Navigator.pop(context);
  }





  // Función para cargar pallets con paginación o búsqueda
  Future<void> loadPallets({String searchTerm = ''}) async {
    if (isLoading || (!hasMoreData && !isSearching)) return; // Evitar cargas duplicadas si ya se está cargando o no hay más datos, excepto si estamos buscando

    isLoading = true; // Inicia el estado de carga
    //notifyListeners(); // Notificar cambios para actualizar la UI

    try {
      List<Pallet> newPallets = await _palletsProvider.getAllPalets(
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


  void selectPalet(String paletId, String description, Function refresh) {
    // Buscar el pallet en la lista principal
    Pallet palletToUpdate = pallet.firstWhere((p) => p.id == paletId, orElse: () => null);

    if (palletToUpdate != null) {
      if (!selectedPalets.any((p) => p.id == paletId)) {
        selectedPalets.add(palletToUpdate); // Agregar a la lista seleccionada
        palletToUpdate.isSelected = true; // Marcar como seleccionado
        print("Palet añadido: Pallet $description");
      }
    }

    isSearchExpanded = false; // Contraer el buscador
    focusNode.unfocus(); // Ocultar teclado
    notifyListeners(); // Notificar cambios
    refresh(); // Refrescar la interfaz
  }


  // Función para eliminar un pallet seleccionado
  void removeSelectedPalet(String paletId) {
    selectedPalets.removeWhere((p) => p.id == paletId); // Eliminar de la lista
    print("Palet eliminado: $paletId");
    notifyListeners(); // Notificar cambios
  }


  List<Pallet> getFilteredPalets() {
    if (pallet == null || pallet.isEmpty) {
      return [];
    }

    return pallet.where((palet) {
      final fullName = palet.descripcion ?? '';
      return fullName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }



  void dispose() {
    focusNode.dispose(); // Liberar FocusNode cuando no se usa
  }

  void alternarBusquedExpandida(Function refresh) {
    isSearchExpanded = !isSearchExpanded;
    refresh();
  }

  void actualizarConsultaBusqueda(String query) {
    searchQuery = query;
    //refresh();
  }

// Función para limpiar el campo de búsqueda y recargar la lista completa
  void clearSearch() {
    searchTerm = ''; // Limpiar el término de búsqueda
    //currentPage = 1; // Reiniciar la página a 1
    //hasMoreData = true; // Permitir cargar más datos si hay más
    //pallet.clear(); // Limpiar la lista actual de pallets
    //loadPallets(); // Cargar todos los pallets sin filtro
    notifyListeners(); // Actualizar la interfaz

    isSearchExpanded = false;
    focusNode.unfocus(); // Ocultar el teclado
    refresh();
  }


// Función para manejar el cambio de texto en el buscador
  void onChangeText(String text) {
    const duration = Duration(milliseconds: 400); // Esperar 800ms antes de ejecutar la búsqueda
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


  void cancelAlert() {
    Navigator.pop;
  }

  void cancel() {
    Navigator.pop(context);
  }

}