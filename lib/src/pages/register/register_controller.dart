import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bonilla_portal/src/provider/users_provider.dart';

import '../../models/response_api.dart';
import '../../utils/my_colors.dart';
import '../../utils/my_snackbar.dart';

class RegisterController {
  BuildContext? context;
  UsersProvider usersProvider = new UsersProvider();

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastnameController = TextEditingController();
  TextEditingController razonSocialController = TextEditingController();
  TextEditingController numDocumentController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPassswordController = TextEditingController();

  Future<void> init(BuildContext? context, void Function() refresh) async {
    this.context = context;
    usersProvider.init(context);
  }

  void back() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pop(ctx);
  }

  Future<void> register() async {
    final ctx = context;
    if (ctx == null) return;
    String firstName = firstNameController.text.trim();
    String lastName = lastnameController.text.trim();
    String userName = userNameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String confirmPassword = confirmPassswordController.text.trim();

    if (email.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty ||
        userName.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text("Debes ingresar todos los campos")));
      return;
    }


    if (password.length < 6) {
      MySnackbar.show(ctx, 'La contraseña debe tener al menos 6 caracteres');
      return;

      //  la expresión regular r'[a-z]' verifica si la cadena password contiene al menos una letra minúscula.
      //  Si la validación falla, se muestra un mensaje indicando que la contraseña debe contener al menos una minúscula.
    } else if (!RegExp(r'[a-z]').hasMatch(password)) {
      MySnackbar.show(ctx, 'La contraseña debe contener al menos una minúscula');
      return;

      // la expresión regular r'\d' verifica si la cadena password contiene al menos un dígito.
      // Si la validación falla, muestra un mensaje indicando que la contraseña debe contener al menos un dígito.
    }  else if (!RegExp(r'\d').hasMatch(password)) {
      MySnackbar.show(ctx, 'La contraseña debe contener al menos un dígito');
      return;

      //la expresión regular r'[^\w\s]' verifica si la cadena password contiene al menos un
      // carácter que no es alfanumérico ni un espacio en blanco. Si la validación falla,
      // muestra un mensaje indicando que la contraseña debe contener al menos un carácter no alfanumérico
    } else if (!RegExp(r'[^\w\s]').hasMatch(password)) {
      MySnackbar.show(ctx, 'La contraseña debe contener al menos un carácter no alfanumérico');
      return;

      //  la expresión regular r'[A-Z]' verifica si la cadena password contiene al menos una letra mayúscula.
      //  Si la validación falla, se muestra un mensaje indicando que la contraseña debe contener al menos una mayúscula.
    } else if (!RegExp(r'[A-Z]').hasMatch(password)) {
      MySnackbar.show(ctx, 'La contraseña debe contener al menos una mayúscula');
      return;
    }


    if (password != confirmPassword) {
      // Mostrar un mensaje al usuario si las contraseñas no coinciden
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text("Las contraseñas no coinciden")));
      return;
    }

    // Mostrar indicador de carga mientras se valida el inicio de sesión
    showDialog(
      //barrierColor: Colors.black54,
      //barrierLabel: 'Estamos cargando tus datos',
      context: ctx,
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

    ResponseApi responseApi = await usersProvider.create(firstName, lastName, userName, email, password, confirmPassword);

    // Cerrar el indicador de carga después de recibir la respuesta
    Navigator.pop(ctx);

    if (responseApi.status == 201) {
      Fluttertoast.showToast(msg: responseApi.detail ?? '');
      // Si la respuesta es exitosa, hacer algo (navegar a otra página, mostrar mensaje de éxito, etc.)
      Navigator.pushNamed(ctx, 'login'); // Suponiendo que '/home' es la ruta a la que deseas navegar
    } else {
      // Si la API retorna un error, mostrarlo en un Snackbar
      // Eisten dos respuestas en el servidor, 1 en message y otro en errors(que devuelve una lista de mensajes)
      //Fluttertoast.showToast(msg: responseApi.errors.toString());

      Fluttertoast.showToast(msg: responseApi.detail ?? '');
      Fluttertoast.showToast(msg: responseApi.detail ?? '');
      //ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(responseApi.message)));
    }
  }
}