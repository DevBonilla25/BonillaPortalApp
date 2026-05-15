import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';

class NetworkHelper {
  static Future<bool> checkInternetConnection(BuildContext context) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      Fluttertoast.showToast(
          msg: 'No tienes acceso a Internet. Conéctate a una red Wi-Fi o de datos móviles.');
      return false;
    }
    return true;
  }

  static void showLoadingDialog(BuildContext context) {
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
  }

  static void closeLoadingDialog(BuildContext context) {
    Navigator.pop(context);
  }
}
