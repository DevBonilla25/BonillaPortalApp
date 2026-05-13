import 'dart:async';
import 'dart:convert';
import 'package:bonilla_portal/main.dart';
import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:bonilla_portal/src/provider/users_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/transfers_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../provider/pallets_provider.dart';
import '../../../../utils/my_colors.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'dart:io';
import 'package:image_picker/image_picker.dart';



class TransfersCreateController with ChangeNotifier {

  late BuildContext context;
  late VoidCallback refresh;
  List<User> users = [];
  List<Pallet> pallet = [];
  UsersProvider _usersProvider = UsersProvider();
  final PalletsProvider _palletsProvider = PalletsProvider();
  final TransfersProvider _transfersProvider = TransfersProvider();
  late User user;

  Timer? searchOnStoppedTyping;
  String userName = '';


  // Agrega esta variable para controlar si está enviando la transferencia
  String searchQuery = '';
  String selectedUserId = '';
  String selectedUserName = '';
  String selectedUserLastName = '';
  String selectedUserToken = '';
  String tokenUserEnvia = '';

  String selectedPaletDescription = '';
  String selectedPaletId = '';

  bool isSearchExpanded = false; // Controla si el buscador está expandido
  bool isLoading = false; // Para indicar si se están cargando datos
  int currentPage = 1; // Página actual para la paginación
  bool hasMoreData = true; // Para saber si hay más datos por cargar
  bool isSearching = false; // Nueva bandera para saber si estamos buscando


  // IMAGENES
  File? imageFile;

  FocusNode focusNode = FocusNode(); // Controlar el enfoque del TextField
  String errorMessage = '';
  ConnectivityResult _connectionStatus = ConnectivityResult.none;
  final Connectivity _connectivity = Connectivity();


  final SharedPref _sharedPref =  SharedPref();

  Future init(BuildContext context, VoidCallback refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user') ?? {});
    _palletsProvider.init(context, user);
    refreshData();
    // Cargar la primera página de datos
    await loadPalletsById();
    refresh();
    await pushNotificationsProvider.initPushNotifications();

    _initConnectivity();
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      _connectionStatus = result;
      if (_connectionStatus != ConnectivityResult.none) {
        getUsers();  // Si recuperamos la conectividad, cargamos los usuarios automáticamente
        loadPalletsById();
        loadPallets();
      }
    });


    try {
      await getUsers(); // Intentar obtener los usuarios
    } catch (e) {
      print('Error al obtener usuarios: $e');
    }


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

  void enviarTransfer() async {
    // Mostrar indicador de carga mientras se envía la transferencia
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


    // SE COMENTA ESTE CONDICIONAL PARA NO ENVIAR IMAGEN
    /*
    if (imageFile == null) {
      MySnackbar.show(context, 'Selecciona una imagen');
      return;
    }
    */

    Transfer transfer = Transfer(
      codigoInterno: DateTime.now().toString(),
      fechaEnvio: DateTime.now(),
      idUserEnvia: user.id ?? '',
      nombreUserEnvia: "${user.nombres} ${user.apellidos}",
      idUserRecibe: selectedUserId,
      nombreUserRecibe: "$selectedUserName $selectedUserLastName",
      estado: "Por Recibir",
      palets: pallet.where((p) => p.isSelected == true).toList(),
      jsonPalets: jsonEncode(pallet.where((p) => p.isSelected == true).map((p) => int.tryParse(p.id ?? '0') ?? 0).toList()),
    );

    print('ID del usuario receptor: $selectedUserName - $selectedUserId');
    print('Token FCM del usuario receptor: $selectedUserToken');

    try {
      // SE COMENTA ESTA LINEA PARA NO ENVIAR IMAGEN
      //bool success = await _transfersProvider.createTransfer(transfer);

      bool success = await _transfersProvider.createTransferWithImage(transfer, imageFile);
      Navigator.of(context).pop(); // Cerrar el indicador de carga

      if (success) {
        Fluttertoast.showToast(msg: 'Transferencia creada con éxito');
        //Fluttertoast.showToast(msg: 'Transferencia creada con éxito', toastLength: Toast.LENGTH_LONG);
        sendNotification(selectedUserToken);

        /*
        // Logica de la obtencion del token de Firebase al usuario a enviar
        print('Token FCM del usuario receptor: $selectedUserToken');
        // Asegúrate de que el `selectedUserToken` no sea nulo ni vacío
        if (selectedUserToken == null || selectedUserToken.isEmpty) {
          print('Error: El token de Firebase es nulo o está vacío');
          return;
        }
        User recibeUser = await _usersProvider.getById(transfer.idUserRecibe);
        sendNotification(recibeUser.firebaseToken);

        // Llamada al microservicio de notificaciones
        await _transfersProvider.sendNotification(
            selectedUserToken,  // Token FCM del usuario receptor
            'Nueva Transferencia',  // Título de la notificación
            'Has recibido una nueva transferencia con código: ${transfer.codigoInterno}'  // Cuerpo de la notificación
        );

         */



        Navigator.of(context).pop(true);  // Redirigir a la pantalla anterior
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear la transferencia. Inténtalo de nuevo.')),
        );
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error durante el envío: $e')),
      );
    }
  }



  Future selectImage(ImageSource imageSource) async {
    final pickedFile = await ImagePicker().pickImage(source: imageSource);
    if (pickedFile != null) {
      imageFile = File(pickedFile.path);
    }
    Navigator.pop(context);
    refresh();
  }

  void showAlertDialog() {
    final imagePickButtonStyle = ElevatedButton.styleFrom(
      backgroundColor: MyColors.secondyColor,
      foregroundColor: Colors.white,
    );

    Widget galleryButton = ElevatedButton(
        style: imagePickButtonStyle,
        onPressed: () {
          selectImage(ImageSource.gallery);
        },
        child: const Text('GALERIA')
    );

    Widget cameraButton = ElevatedButton(
        style: imagePickButtonStyle,
        onPressed: () {
          selectImage(ImageSource.camera);
        },
        child: const Text('CAMARA')
    );

    AlertDialog alertDialog = AlertDialog(
      title: Text(
        'Selecciona una imagen',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        galleryButton,
        cameraButton
      ],
    );

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return alertDialog;
        }
    );
  }

  void back() {
    Navigator.pop(context);
  }

  // Función para cargar pallets con paginación
  Future<void> loadPalletsById() async {
    print('Cargando palets ');
    if (isLoading || !hasMoreData) return; // Evitar cargas duplicadas si ya se está cargando o no hay más datos

    isLoading = true; // Inicia el estado de carga
    notifyListeners(); // Notificar cambios para actualizar la UI

    try {
      // Obtener la lista de pallets paginada
      List<Pallet> newPallets = await _palletsProvider.getPaletsByUser(
        user.id ?? '',
        page: currentPage,
        pageSize: 10, // Página actual con un tamaño fijo
      );
      notifyListeners(); // Notificar cambios para actualizar la UI
      if (newPallets.isEmpty) {
        hasMoreData = false; // Si no hay nuevos pallets, no hay más datos por cargar
      } else {
        currentPage++; // Incrementar la página para la próxima carga
        pallet.addAll(newPallets); // Agregar los nuevos pallets a la lista existente
      }
    } catch (e) {
      print('Error al cargar pallets: $e');
    } finally {
      isLoading = false; // Termina el estado de carga
      notifyListeners(); // Actualizar la UI una vez que la carga termina
    }
  }








  // Función para cargar pallets con paginación o búsqueda
  Future<void> loadPallets({String searchTerm = ''}) async {
    if (isLoading || (!hasMoreData && !isSearching)) return; // Evitar cargas duplicadas si ya se está cargando o no hay más datos, excepto si estamos buscando

    isLoading = true; // Inicia el estado de carga
    notifyListeners(); // Notificar cambios para actualizar la UI

    try {
      List<Pallet> newPallets = await _palletsProvider.getAllPalets(
        //user.id,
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







  Future<void> getPaletsAll() async {
    try {
      isLoading = true;   // Inicia el estado de carga
      errorMessage = ''; // Resetea el mensaje de error
      refresh();          // Actualiza la vista

      pallet = await _palletsProvider.getAllPalets();

      if (pallet.isEmpty) {
        throw Exception('No se pudieron cargar los pallets');
      }

      refresh(); // Si todo sale bien, actualiza la vista
    } catch (e) {
      errorMessage = e.toString();  // Captura el error
    } finally {
      isLoading = false;  // Termina el estado de carga
      refresh();          // Actualiza la vista
    }
  }

  // Función para seleccionar el usuario y almacenar su información
  void selectPalet(String paletId,String description, Function refresh,) {
    selectedPaletId = paletId;
    selectedPaletDescription = description;
    print("El usuario es ${selectedPaletDescription}");

    isSearchExpanded = false; // Contraer el buscador al seleccionar
    focusNode.unfocus(); // Ocultar el teclado
    refresh(); // Refrescar la interfaz

  }

  List<Pallet> getFilteredPalets() {
    if (pallet.isEmpty) {
      return [];
    }

    return pallet.where((palet) {
      final fullName = palet.descripcion ?? '';
      return fullName.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }





// Función para refrescar los pallets (por ejemplo, en pull-to-refresh)
  Future<void> refreshData() async {
    currentPage = 1;
    hasMoreData = true;
    pallet.clear(); // Limpiar la lista de pallets antes de refrescar
    selectUser('', '', '', '', refresh);
    imageFile = null;
    await loadPalletsById(); // Volver a cargar con el término actual (o sin búsqueda)
    refresh();
  }



  /*
  Future<void> sendPushNotification(String recipientUserId, String codigoTransferencia) async {
    // Obtener el token del usuario receptor desde tu proveedor de usuarios o backend
    String deviceToken = await _usersProvider.token;

    if (deviceToken != null && deviceToken.isNotEmpty) {
      PushNotificationsProvider pushNotificationsProvider = PushNotificationsProvider();

      // Llamar al método para enviar la notificación
      await pushNotificationsProvider.sendMessage(
          deviceToken,
          'Nueva Transferencia',
          //'Has recibido una nueva transferencia con código: $codigoTransferencia'
      );
    } else {
      print("No se encontró el token del dispositivo del usuario");
    }
  }

   */

  Future<void> _initConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _connectionStatus = result;
      if (_connectionStatus != ConnectivityResult.none) {
        await getUsers();  // Si hay conectividad, cargamos los usuarios al iniciar
      }
    } catch (e) {
      print("Error al verificar la conectividad: $e");
    }
  }


  Future<void> getUsers() async {
    try {
      isLoading = true;   // Inicia el estado de carga
      errorMessage = ''; // Resetea el mensaje de error
      refresh();          // Actualiza la vista

      users = await _usersProvider.getUsers();

      if (users.isEmpty) {
        throw Exception('No se pudieron cargar los usuarios');
      }

      refresh(); // Si todo sale bien, actualiza la vista
    } catch (e) {
      errorMessage = e.toString();  // Captura el error
    } finally {
      isLoading = false;  // Termina el estado de carga
      refresh();          // Actualiza la vista
    }
  }

  // Función para seleccionar el usuario y almacenar su información
  void selectUser(String userId, String nombres, String apellidos, String firebaseToken, Function refresh,) {
    selectedUserId = userId;
    selectedUserName = nombres;
    selectedUserLastName = apellidos;
    selectedUserToken = firebaseToken;
    print("El usuario es ${selectedUserName} con token :  ${selectedUserToken}");

    isSearchExpanded = false; // Contraer el buscador al seleccionar
    focusNode.unfocus(); // Ocultar el teclado
    refresh(); // Refrescar la interfaz

  }

  List<User> getFilteredUsers() {
    if (users.isEmpty) {
      return [];
    }

    return users.where((user) {
      final fullName = '${user.razonSocial ?? ''} ${user.nombres ?? ''} ${user.apellidos ?? ''} ${user.rol ?? ''}';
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

  void actualizarConsultaBusqueda(String query, Function refresh) {
    searchQuery = query;
    refresh();
  }

  void cerrarBuscador(Function refresh) {
    isSearchExpanded = false;
    focusNode.unfocus(); // Ocultar el teclado
    refresh();
  }

  void handleCheckboxChange(int index, bool isSelected, Pallet pallet) {
    // Asegúrate de modificar el estado directamente en el objeto pallet
    pallet.isSelected = isSelected;

    // Imprimir mensajes según el estado
    if (isSelected) {
      print('Pallet ${pallet.descripcion} ha sido marcado.');
    } else {
      print('Pallet ${pallet.descripcion} ha sido desmarcado.');
    }

    // Refresca la UI para reflejar los cambios
    refresh();
  }

  void cancelAlert() {
    Navigator.pop(context);
  }

  void cancel() {
    Navigator.pop(context);
  }

  void goToAddress() {
    Navigator.pushNamed(context, 'client/address/create');
  }
}