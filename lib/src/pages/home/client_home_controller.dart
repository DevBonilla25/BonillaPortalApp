import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/category.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/categories_provider.dart';
import 'package:bonilla_portal/src/provider/pallets_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import '../client/pallets/detail/pallets_detail_page.dart';


class ClientHomeController {

  BuildContext context;
  final SharedPref _sharedPref = SharedPref();
  GlobalKey<ScaffoldState> key = GlobalKey<ScaffoldState>();
  Function refresh;
  User user;
  final CategoriesProvider _categoriesProvider = CategoriesProvider();
  final PalletsProvider _productsProvider = PalletsProvider();

  List<Category> categories = [];
  List<Pallet> product = [];
  List<Pallet> productRandom = [];
  //productRandom.shuffle(Random()); // Mezclar aleatoriamente los elementos


  Timer searchOnStoppedTyping;
  String productName = '';
  String categoryName = '';


  Future init(BuildContext context, Function refresh) async{
    this.context = context;
    this.refresh = refresh;
    user = User.fromJson(await _sharedPref.read('user'));
    _categoriesProvider.init(context);
    _productsProvider.init(context, user);
    getCategories();
    getProductsRecentAdd();
    getProductsRandom();
    refresh();
  }

  void getProductsRecentAdd() async{
    product = await _productsProvider.listProductsRecentAdd();
    refresh();
  }

  void getProductsRandom() async{
    productRandom = await _productsProvider.listProductsRandom();
    refresh();
  }

  /*
  void getSubCategories() async {
    subcategories = await _subCategoriesProvider.getAll();
    refresh();

  }
   */

  void onChangeText (String text) {
    Duration duration = const Duration(milliseconds: 800);

    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping.cancel();
      refresh();
    }

    searchOnStoppedTyping = Timer(duration, () {
      productName = text;

      refresh();
      print('TEXTO COMPLETO: $productName');
    });
  }

  void onChangeTextCategory (String text) {
    Duration duration = const Duration(milliseconds: 800);

    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping.cancel();
      refresh();
    }

    searchOnStoppedTyping = Timer(duration, () {
      categoryName = text;

      refresh();
      print('TEXTO COMPLETO: $categoryName');
    });
  }

  Future<List<Pallet>> getProductsBySubcategory(String idSubcategory, String productName) async {

    if (productName.isEmpty) {
      return await _productsProvider.getByCategory(idSubcategory);
    }
    else {
      return await _productsProvider.getByCategoryAndProductName(idSubcategory, productName);

    }

  }

  Future<List<Pallet>> getProducts(String idCategory, String productName) async {

    if (productName.isEmpty) {
      return await _productsProvider.getByCategory(idCategory);
    }
    else {
      return await _productsProvider.getByCategoryAndProductName(idCategory, productName);

    }

  }

  void getCategories() async {
    categories = await _categoriesProvider.getAll();
    refresh();
  }

  void openBottomSheet(Pallet pallet) {
    showMaterialModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),),
        context: context,
        builder: (context) => UserPalletsDetailPage(pallet: pallet,)
    );
  }

  void logout() {
    _sharedPref.logout(context);
  }


  void openDrawer() {
    key.currentState.openDrawer();
  }

  void goToUserAccountPage() {
    Navigator.pushNamed(context, 'user/account');
  }

  void goToContactPage() {
    Navigator.pushNamed(context, 'client/contact');
  }

  void goToHomePage() {
    Navigator.pushNamed(context, 'home');
  }

  void goToPalletsListPage() {
    Navigator.pushNamed(context, 'pallets/list');
  }

  void goToCategoriesClientPage() {
    Navigator.pushNamed(context, 'client/categories/list');
  }

  void goToTransfersCreatePage() {
    Navigator.pushNamed(context, 'transfers/create');
  }

  void goToTransfersListPage() {
    Navigator.pushNamed(context, 'transfers/list');
  }

  void goToRoles() {
    Navigator.pushNamedAndRemoveUntil(context, 'roles', (route) => false);
  }

}
