import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'my_colors.dart';


//Esta clase manejará la verificación de conectividad y mostrará o cerrará el showDialog según sea necesario.

class NetworkHelper {
  // Verificar si hay conexión a Internet
  static Future<bool> checkInternetConnection(BuildContext context) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      Fluttertoast.showToast(
          msg: 'No tienes acceso a Internet. Conéctate a una red Wi-Fi o de datos móviles.');
      return false; // No hay conexión
    }
    return true; // Hay conexión
  }

  // Mostrar diálogo de carga
  static void showLoadingDialog(BuildContext context) {
    // Mostrar indicador de carga mientras se valida la respuesta de la API
    showDialog(
      //barrierColor: Colors.black54,
      //barrierLabel: 'Estamos cargando tus datos',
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
  }

  // Cerrar diálogo de carga
  static void closeLoadingDialog(BuildContext context) {
    Navigator.pop(context);
  }
}
