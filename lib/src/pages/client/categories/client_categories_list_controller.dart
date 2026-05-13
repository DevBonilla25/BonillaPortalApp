import 'dart:async';

import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/category.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/categories_provider.dart';
import 'package:bonilla_portal/src/provider/pallets_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
//import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import '../../../models/sub_category.dart';
import '../../../provider/sub_categories_provider.dart';
import '../pallets/detail/pallets_detail_page.dart';


class ClientCategoriesListController {

  BuildContext? context;
  final SharedPref _sharedPref = SharedPref();
  GlobalKey<ScaffoldState> key = GlobalKey<ScaffoldState>();
  Function? refresh;
  User? user;
  final CategoriesProvider _categoriesProvider = CategoriesProvider();
  final PalletsProvider _productsProvider = PalletsProvider();
  final SubCategoriesProvider _subCategoriesProvider = SubCategoriesProvider();


  List<Category> categories = [];
  List<SubCategory> subcategories = [];
  String? idCategory;//ALMACENAR EL ID DE LA CATEGORIA SELECCIONADA
  String? idSubCategory;

  Timer? searchOnStoppedTyping;
  String? productName = '';
  String? subcategoryName = '';
  String? categoryName = '';
  String? option;


  Future init(BuildContext context, Function refresh) async{
    this.context = context;
    this.refresh = refresh;
    //user = User.fromJson(await _sharedPref.read('user'));
    _categoriesProvider.init(context);
    //_categoriesProvider.init(context, user);
    _productsProvider.init(context, user);
    _subCategoriesProvider.init(context, user);
    getCategories();
    refresh();
    //getSubCategoriesById(option);
  }

  void getSubCategoriesById(option) async {
    subcategories = await _subCategoriesProvider.getBySubCategory(idCategory ?? '');
    refresh?.call();

  }

  void getSubCategories() async {
    subcategories = await _subCategoriesProvider.getAll();
    refresh?.call();

  }

  void goToContactPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'client/contact');
  }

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

  Future<List<Pallet>> getProductsBySubcategory(String idSubcategory, String? productName) async {
    final pn = productName ?? '';
    if (pn.isEmpty) {
      return await _productsProvider.getBySubcategory(idSubcategory);
    }
    else {
      return await _productsProvider.getByCategoryAndProductName(idSubcategory, pn);

    }

  }

  Future<List<Pallet>> getProducts(String? idCategory, String? productName) async {
    final cid = idCategory ?? '';
    final pn = productName ?? '';
    if (pn.isEmpty) {
      return await _productsProvider.getByCategory(cid);
    }
    else {
      return await _productsProvider.getByCategoryAndProductName(cid, pn);

    }

  }


  void getCategories() async {
    categories = await _categoriesProvider.getAll();
    refresh?.call();
  }

  /*
  La llamada a las categorias original

  void getCategories() async {
    categories = await _categoriesProvider.getAll();
    refresh();
  }
   */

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

  void goToUpdatePage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'client/update');
  }

  void goToHomePage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'home');
  }

  void goToCategoriesClientPage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'client/categories/list');
  }

  void goToOrderCreatePage() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamed(ctx, 'client/orders/list');
  }

  void goToRoles() {
    final ctx = context;
    if (ctx == null) return;
    Navigator.pushNamedAndRemoveUntil(ctx, 'roles', (route) => false);
  }

}