/*
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';


class ConnectivityService with ChangeNotifier {
  bool _hasInternet = true;

  ConnectivityService() {
    _checkConnectivity(); // Verificar inicialmente la conexión
    _startMonitoring(); // Empezar a monitorear cambios en la conectividad
  }

  bool get hasInternet => _hasInternet;

  void _checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    _hasInternet = connectivityResult != ConnectivityResult.none;
    notifyListeners();
  }

  void _startMonitoring() {
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      _hasInternet = result != ConnectivityResult.none;
      notifyListeners();
    });
  }

  void showNoConnectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Sin conexión a Internet", style: TextStyle(color: MyColors.secondyColor),),
          content: Text("Por favor, verifica tu conexión a Internet e inténtalo de nuevo.", style: TextStyle(color: Color(0xff78828a)),),
          actions: [
            MaterialButton(
              color: MyColors.secondyColor,
              onPressed: () {
                // Cancelar la acción y cerrar el cuadro de diálogo
                Navigator.pop(context);
              },
              child: Text('Ok', style: TextStyle(color: Colors.white),),
            ),
          ],
        );
      },
    );
  }
}


 */