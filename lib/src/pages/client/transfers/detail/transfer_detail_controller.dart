import 'package:bonilla_portal/main.dart';
import 'package:bonilla_portal/src/provider/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../provider/pallets_provider.dart';
import '../../../../provider/transfers_provider.dart';

class TransfersDetailController {

  late BuildContext context;
  late Function refresh;

  late Pallet pallet;

  int counter = 1;
  late double palletPrice;

  final SharedPref _sharedPref = SharedPref();

  double total = 0;
  late Transfer transfer;

  late User user;
  TransfersProvider _transfersProvider = TransfersProvider();
  PalletsProvider _ordersProvider = PalletsProvider();
  UsersProvider _usersProvider = UsersProvider();
  String? imageFile; // Aquí se almacenará la imagen si el usuario la proporciona

  TextEditingController observacionesController = TextEditingController();

  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user') ?? {});
    _transfersProvider.init(context, user);
    _ordersProvider.init(context, user);
    await pushNotificationsProvider.initPushNotifications();
    getUsers();
    refresh();
  }






  void sendNotification(String token, String estado, String tipoOperacion) {
    Map<String, dynamic> data = {
      'click_action': 'FLUTTER_NOTIFICATION_CLICK',
    };

    String titulo = tipoOperacion == 'transferencia'
        ? 'Transferencia $estado'
        : 'Reclamo $estado';

    String mensaje = tipoOperacion == 'transferencia'
        ? '${user.nombres} ${user.apellidos} ha $estado su transferencia de palets con código: ${transfer.codigoInterno}'
        : '${user.nombres} ${user.apellidos} ha $estado su reclamo de palets con código: ${transfer.codigoInterno}';

    pushNotificationsProvider.sendMessage(token, data, titulo, mensaje);

    print('Enviando notificación a token: $token sobre el estado de la $tipoOperacion: $estado');
  }

  Future<void> _processTransfer(String transferenciaId, String estado, String tipoOperacion) async {
    String observaciones = observacionesController.text;

    // Mostrar indicador de carga mientras se procesa la solicitud
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    // Obtener el token del usuario correspondiente
    String? tokenUsuario;
    if (tipoOperacion == 'transferencia' || tipoOperacion == 'reclamo') {
      User userEnvia = await _usersProvider.getUserById(transfer.idUserEnvia ?? '');
      tokenUsuario = userEnvia.firebaseToken;
    } else {
      User userRecibe = await _usersProvider.getUserById(transfer.idUserRecibe ?? '');
      tokenUsuario = userRecibe.firebaseToken;
    }

    // Realizar la solicitud para procesar la transferencia o reclamo
    bool success = await _transfersProvider.processTransfer(
      transferenciaId,
      estado,
      observaciones, // Observaciones del usuario
      imageFile ?? '',
    );

    // Cerrar el indicador de carga
    Navigator.pop(context);

    if (success) {
      // Mostrar mensaje de éxito y enviar notificación
      if (estado == 'aceptar') {
        Fluttertoast.showToast(msg: '$tipoOperacion Aceptada con éxito.');
        if (tokenUsuario != null && tokenUsuario.isNotEmpty) {
          sendNotification(tokenUsuario, 'aceptado', tipoOperacion);
        }
      } else if (estado == 'rechazar') {
        Fluttertoast.showToast(msg: '$tipoOperacion Rechazada con éxito.');
        if (tokenUsuario != null && tokenUsuario.isNotEmpty) {
          sendNotification(tokenUsuario, 'rechazado', tipoOperacion);
        }
      }

      Navigator.of(context).pop(true);  // Redirigir o actualizar vista
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar la $tipoOperacion.')),
      );
    }
  }

  // Método para aceptar transferencia o reclamo
  Future<void> acceptOperation(String id, String tipoOperacion) async {
    await _processTransfer(id, 'aceptar', tipoOperacion);
  }

// Método para rechazar transferencia o reclamo
  Future<void> rejectOperation(String id, String tipoOperacion) async {
    await _processTransfer(id, 'rechazar', tipoOperacion);
  }

// Método para anular transferencia o reclamo
  void anularOperation(String tipoOperacion) async {
    String id = transfer.id ?? '';
    String observaciones = observacionesController.text;

    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    String? tokenUsuario = tipoOperacion == 'transferencia'
        ? (await _usersProvider.getUserById(transfer.idUserRecibe ?? '')).firebaseToken
        : (await _usersProvider.getUserById(transfer.idUserEnvia ?? '')).firebaseToken;

    bool success = await _transfersProvider.anularTransfer(id, observaciones);

    Navigator.pop(context); // Cerrar indicador

    if (success) {
      Fluttertoast.showToast(msg: '$tipoOperacion anulada con éxito.');
      if (tokenUsuario != null && tokenUsuario.isNotEmpty) {
        sendNotification(tokenUsuario, 'anulado', tipoOperacion);
      }
      Navigator.of(context).pop(true);  // Volver a la pantalla anterior
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al anular la $tipoOperacion.')),
      );
    }
  }







  /*
  void sendNotification(String tokenUserRecibe) {
    Map<String, dynamic> data = {
      'click_action': 'FLUTTER_NOTIFICATION_CLICK',
    };

    // Llama al método sendMessage del PushNotificationsProvider
    pushNotificationsProvider.sendMessage(
        tokenUserRecibe,
        data,
        'Transferencia ${transfer.descEstado}',
        '${user.nombres} ${user.apellidos} ha ${transfer.descEstado} tu transferencia de palets código: ${transfer.codigoInterno}'
      //'Has recibido una nueva transferencia'
    );
    print('Enviando notificación a token: $tokenUserRecibe');

  }





  // Método para procesar la transferencia (aceptar o rechazar)
  Future<void> _processTransfer(String transferenciaId, String estado) async {

    String transferenciaId = transfer.id;
    String observaciones = observacionesController.text;
    // Mostrar indicador de carga mientras se procesa la solicitud
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(),
        );
      },
    );


    print('ID del usuario receptor: ${user.nombres} - ${user.apellidos}');
    //sendNotification(transfer.tokenUserEnvia);
    //sendNotification(user.firebaseToken);

    // Realizar la solicitud de procesar la transferencia
    bool success = await _transfersProvider.processTransfer(
      transferenciaId,
      estado,
      observaciones, // Las observaciones que el usuario introduzca
      imageFile, // La imagen si fue seleccionada, de lo contrario será null
    );

    // Cerrar el indicador de carga
    Navigator.pop(context);

    // Mostrar el resultado de la operación
    if (success) {
      //Fluttertoast.showToast(msg: 'Transferencia $estado con éxito.');
      Navigator.of(context).pop(true); // Regresar a la pantalla anterior
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar la transferencia.')),
      );
    }
  }
  */


  // Función para seleccionar una imagen (puedes implementar la lógica para seleccionar imágenes aquí)
  Future<void> selectImage() async {
    // Aquí agregas la lógica para abrir la galería o la cámara
    // y asignar la imagen seleccionada a `imageFile`
  }

  //Recibe el ID de la transfer para luego utilizarlo
  void setTransferById(Transfer transfer) {
    this.transfer = transfer;
    pallet = Pallet();
    final pl = transfer.palets;
    if (pl != null && pl.isNotEmpty) {
      pallet = pl.first;
    }
  }

  Future<Transfer> getTransferById() async {
    if (transfer.id == null) {
      throw Exception('El ID de la transferencia no está definido');
    }

    // Obtén los datos de la transferencia
    Transfer recuperedTransfer = await _transfersProvider.getTransferById(transfer.id ?? '');

    // Asegúrate de que los pallets se asignen correctamente a la propiedad pallets
    if (recuperedTransfer != null && recuperedTransfer.palets != null) {
      this.transfer.palets = recuperedTransfer.palets;
    }

    return this.transfer;
  }

  Future<Transfer> fetchTransferById() async {

    Transfer transfer = await getTransferById();
    // Verificar si la lista de pallets está llegando
    print('Transferencia ID: ${transfer.id}');
    print('Palets transferidos: ${transfer.palets?.length ?? 0}');

    return transfer;
  }

  void updateOrder() async {
    Navigator.pushNamed(context, 'client/orders/map', arguments: pallet.toJson());
  }

  void getUsers() async {
    //users = await _usersProvider.getDeliveryMen();
    refresh();
  }

  Color getColorForStatus(String? status) {
    switch (status ?? '') {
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
      default:
        return Colors.grey; // Color por defecto si el estado no coincide con ninguno
    }
  }

  void close() {
    Navigator.pop(context);
  }


}