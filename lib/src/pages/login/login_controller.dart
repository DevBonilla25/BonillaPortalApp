import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bonilla_portal/src/models/response_api.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/push_notifications_provider.dart';
import 'package:bonilla_portal/src/provider/users_provider.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:bonilla_portal/src/utils/my_snackbar.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';

import '../../utils/networkHelper.dart';



import 'package:firebase_messaging/firebase_messaging.dart';

class LoginController {

  BuildContext context;
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  UsersProvider usersProvider = UsersProvider();
  final SharedPref _sharedPref = SharedPref();

  PushNotificationsProvider pushNotificationsProvider = PushNotificationsProvider();

  String firebaseToken;

  Future<void> init(BuildContext context) async {
    this.context = context;
    await usersProvider.init(context);

    User user = User.fromJson(await _sharedPref.read('user') ?? {});
    print('Usuario: ${user.toJson()}');

    // Obtener el Firebase Token y almacenarlo
    await _getFirebaseToken();

    if (user?.firebaseToken != null) {
      // Guardar token si está disponible
      //pushNotificationsProvider.saveToken(user, context);
      // Verificar si el usuario tiene el token Firebase
      if (user.firebaseToken.length <= 1) {
        Navigator.pushNamedAndRemoveUntil(context, 'client/home', (route) => false);
      }
    }
  }

  Future<void> _getFirebaseToken() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      firebaseToken = await messaging.getToken();
      print("Firebase Token: $firebaseToken");

      // Guardar el token en SharedPreferences o enviarlo al servidor
      _sharedPref.save('firebaseToken', firebaseToken);
    } catch (e) {
      print("Error al obtener el Firebase Token: $e");
    }
  }

  void login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String token = firebaseToken; // Usar el token de Firebase obtenido

    if (email.isEmpty || password.isEmpty) {
      MySnackbar.show(context, "Debes ingresar todos los campos");
      return;
    }

    // Verificar conectividad antes de mostrar el diálogo de carga
    bool hasConnection = await NetworkHelper.checkInternetConnection(context);
    if (!hasConnection) return;

    // Mostrar el diálogo de carga
    NetworkHelper.showLoadingDialog(context);

    // Realizar el proceso de login con el token de Firebase
    dynamic responseApi = await usersProvider.login(email, password, token);

    print('Controlador del Login');
    print('Respuesta object: ${responseApi}');
    print('Respuesta: ${responseApi.toJson()}');

    // Cerrar el indicador de carga
    Navigator.pop(context);

    if (responseApi is User) {
      // Login exitoso
      _sharedPref.save('user', responseApi.toJson());
      Fluttertoast.showToast(msg:  ' Bienvenido ' '${responseApi.nombres}!');
      Navigator.pushNamedAndRemoveUntil(context, 'client/home', (route) => false);
    } else if (responseApi is ResponseApi) {
      // Manejo de errores
      Fluttertoast.showToast(msg: responseApi.detail);
    } else {
      // Manejo de respuesta inesperada
      Fluttertoast.showToast(msg: 'Error inesperado');
    }
  }

  void goToRegisterPage() {
    Navigator.pushNamed(context, 'register');
  }

}








