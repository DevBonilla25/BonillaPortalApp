import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiHelper {

  // Verificar la conectividad a internet
  static Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return false;  // No hay conexión a Internet
    }
    return true;  // Conexión disponible
  }

  // Realizar una solicitud HTTP GET
  static Future<http.Response> get(String url) async {
    if (!await hasInternetConnection()) {
      //throw Exception('No tienes acceso a Internet. Conéctate a una red Wi-Fi o de datos móviles.');
      Fluttertoast.showToast(msg: 'No tienes acceso a Internet. Conéctate a una red Wi-Fi o de datos móviles.');
    }
    return await http.get(Uri.parse(url));
  }

  // Realizar una solicitud HTTP POST
  static Future<http.Response> post(String url, Map<String, dynamic> body) async {
    if (!await hasInternetConnection()) {
      throw Exception('No tienes acceso a Internet. Conéctate a una red Wi-Fi o de datos móviles.');
    }
    return await http.post(Uri.parse(url), body: jsonEncode(body), headers: {
      'Content-Type': 'application/json',
    });
  }
}
