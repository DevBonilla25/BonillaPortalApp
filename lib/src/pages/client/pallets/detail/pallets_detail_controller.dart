import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';



class UserPalletsDetailController {

  late BuildContext context;
  late Function refresh;

  late Pallet pallet;

  int counter = 1;
  late double productPrice;

  final SharedPref _sharedPref = SharedPref();

  List<Pallet> selectedProducts = [];

  Future init(BuildContext context, Function refresh, Pallet product) async {
    this.context = context;
    this.refresh = refresh;
    this.pallet = product;
    //productPrice = product.price;

    //_sharedPref.remove('order');
    selectedProducts = Pallet.fromJsonList(await _sharedPref.read('order')).toList;

    for (var p in selectedProducts) {
      print('Producto seleccionado: ${p.toJson()}');
    }


    refresh();
  }

  /*
  void addToBag() {
    int index = selectedProducts.indexWhere((p) => p.id == pallet.id);

    if(index == -1) { // PRODUCTOS SELECCIONADOS NO EXISTE ESE PRODUCTO
      pallet.quantity ??= 1;

      selectedProducts.add(pallet);
    }
    else {
      selectedProducts[index].quantity = counter;
    }

    _sharedPref.save('order', selectedProducts);
    Fluttertoast.showToast(msg: 'Agregado a  Favoritos');

  }


  void addItem() {
    counter = counter + 1;
    productPrice = pallet.price * counter;
    pallet.quantity = counter;
    refresh();
  }

  void removeItem() {
    if (counter > 1) {
      counter = counter - 1;
      productPrice = pallet.price * counter;
      pallet.quantity = counter;
      refresh();
    }
  }

   */

  void close() {
    Navigator.pop(context);
  }

}