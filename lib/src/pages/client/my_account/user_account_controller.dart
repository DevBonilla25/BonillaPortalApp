import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/response_api.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/users_provider.dart';
import 'package:bonilla_portal/src/utils/my_snackbar.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
//import 'package:sn_progress_dialog/progress_dialog.dart';

class UserAccountController {

  late BuildContext context;
  TextEditingController nameController = TextEditingController();
  TextEditingController lastnameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  UsersProvider usersProvider = UsersProvider();

  XFile? pickedFile;
  File? imageFile;
  late Function refresh;

  //ProgressDialog _progressDialog;

  bool isEnable = true;
  late User user;
  final SharedPref _sharedPref = SharedPref();

  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;

   //_progressDialog = ProgressDialog(context: context);
    user = User.fromJson(await _sharedPref.read('user'));

    //print('TOKEN ENVIADO: ${user.sessionToken}');
    //usersProvider.init(context, sessionUser: user);

    nameController.text = user.nombres ?? '';
    lastnameController.text = user.apellidos ?? '';
    phoneController.text = user.telefono ?? '';
    refresh();
  }

  void changePassword() async {
    String name = nameController.text;
    String lastname = lastnameController.text;
    String phone = phoneController.text.trim();

    if (name.isEmpty || lastname.isEmpty || phone.isEmpty) {
      MySnackbar.show(context, 'Debes ingresar todos los campos');
      return;
    }

    //_progressDialog.show(max: 100, msg: 'Espere un momento...');
    isEnable = false;

    User myUser = User(
        id: user.id,
        nombres: name,
        apellidos: lastname,
        telefono: phone,
        //image: user.image
    );

    Stream stream = await usersProvider.update(myUser, imageFile);
    stream.listen((res) async {

      //_progressDialog.close();

      // ResponseApi responseApi = await usersProvider.create(user);
      ResponseApi responseApi = ResponseApi.fromJson(json.decode(res));
      Fluttertoast.showToast(msg: responseApi.detail ?? '');

      if (responseApi.status == 201) {
        user = await usersProvider.getUserById(myUser.id ?? '');
        print('Usuario obtenido: ${user.toJson()}');
        _sharedPref.save('user', user.toJson());
        Navigator.pushNamedAndRemoveUntil(context, 'client/products/list', (route) => false);
      }
      else {
        isEnable = true;
      }
    });
  }

  Future selectImage(ImageSource imageSource) async {
    final file = await ImagePicker().pickImage(source: imageSource);
    pickedFile = file;
    if (file != null) {
      imageFile = File(file.path);
    }
    Navigator.pop(context);
    refresh();
  }

  void showAlertDialog() {
    Widget galleryButton = ElevatedButton(
        onPressed: () {
          selectImage(ImageSource.gallery);
        },
        child: Text('GALERIA')
    );

    Widget cameraButton = ElevatedButton(
        onPressed: () {
          selectImage(ImageSource.camera);
        },
        child: Text('CAMARA')
    );

    AlertDialog alertDialog = AlertDialog(
      title: Text('Selecciona tu imagen'),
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


}