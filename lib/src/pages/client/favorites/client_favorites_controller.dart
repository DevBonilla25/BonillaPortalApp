import 'package:flutter/cupertino.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';

import '../../../provider/favorites_provider.dart';



class ClientFavoritesController {

  late BuildContext context;
  late Function refresh;

  late Pallet pallet;


  int counter = 1;
  late double productPrice;

  final FavoritesProvider _favoritesProvider = FavoritesProvider();

  final SharedPref _sharedPref = SharedPref();

  List<Pallet> selectedProducts = [];
  double total = 0;
  late User user;


  Future init(BuildContext context, Function refresh) async {
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user'));
    selectedProducts = Pallet.fromJsonList(await _sharedPref.read('order')).toList;
    _favoritesProvider.init(context, user);

    refresh();
  }





  void deleteItem(Pallet pallet) {
    selectedProducts.removeWhere((p) => p.id == pallet.id);
    _sharedPref.save('order', selectedProducts);
  }

  void goToAddress() {
    Navigator.pushNamed(context, 'client/address/create');
  }
}