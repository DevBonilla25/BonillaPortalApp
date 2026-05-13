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

  BuildContext? context;
  final SharedPref _sharedPref = SharedPref();
  GlobalKey<ScaffoldState> key = GlobalKey<ScaffoldState>();
  Function? refresh;
  User? user;
  final CategoriesProvider _categoriesProvider = CategoriesProvider();
  final PalletsProvider _productsProvider = PalletsProvider();

  List<Category> categories = [];
  List<Pallet> product = [];
  List<Pallet> productRandom = [];
  //productRandom.shuffle(Random()); // Mezclar aleatoriamente los elementos


  Timer? searchOnStoppedTyping;
  String productName = '';
  String categoryName = '';


  Future init(BuildContext? context, Function refresh) async{
    this.context = context;
    this.refresh = refresh;
    final c = context;
    if (c == null) return;
    final u = User.fromJson(await _sharedPref.read('user') ?? {});
    user = u;
    _categoriesProvider.init(c);
    _productsProvider.init(c, u);
    getCategories();
    getProductsRecentAdd();
    getProductsRandom();
    refresh?.call();
  }

  void getProductsRecentAdd() async{
    product = await _productsProvider.listProductsRecentAdd();
    refresh?.call();
  }

  void getProductsRandom() async{
    productRandom = await _productsProvider.listProductsRandom();
    refresh?.call();
  }

  /*
  void getSubCategories() async {
    subcategories = await _subCategoriesProvider.getAll();
    refresh?.call();

  }
   */

  void onChangeText (String text) {
    Duration duration = const Duration(milliseconds: 800);

    searchOnStoppedTyping?.cancel();

    searchOnStoppedTyping = Timer(duration, () {
      productName = text;

      refresh?.call();
      print('TEXTO COMPLETO: $productName');
    });
  }

  void onChangeTextCategory (String text) {
    Duration duration = const Duration(milliseconds: 800);

    searchOnStoppedTyping?.cancel();

    searchOnStoppedTyping = Timer(duration, () {
      categoryName = text;

      refresh?.call();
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
    refresh?.call();
  }

  void openBottomSheet(Pallet pallet) {
    final ctx = context;
    if (ctx == null) return;
    showMaterialModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),),
        context: ctx,
        builder: (context) => UserPalletsDetailPage(pallet: pallet,)
    );
  }

  void logout() {
    _sharedPref.logout(context);
  }


  void openDrawer() {
    key.currentState?.openDrawer();
  }

  void goToUserAccountPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'user/account');
  }

  void goToContactPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'client/contact');
  }

  void goToHomePage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'home');
  }

  void goToPalletsListPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'pallets/list');
  }

  void goToCategoriesClientPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'client/categories/list');
  }

  void goToTransfersCreatePage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'transfers/create');
  }

  void goToTransfersListPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'transfers/list');
  }

  void goToRoles() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamedAndRemoveUntil(ctx, 'roles', (route) => false);
  }

}
