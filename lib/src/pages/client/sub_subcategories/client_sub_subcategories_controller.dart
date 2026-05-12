import 'dart:async';

import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/models/category.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/models/user.dart';
import 'package:bonilla_portal/src/provider/categories_provider.dart';
import 'package:bonilla_portal/src/provider/pallets_provider.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import '../../../models/sub_category.dart';
import '../../../provider/sub_categories_provider.dart';
import '../pallets/detail/pallets_detail_page.dart';

class ClientSubSubcategoriesController {
  BuildContext context;
  final SharedPref _sharedPref = SharedPref();
  GlobalKey<ScaffoldState> key = GlobalKey<ScaffoldState>();
  Function refresh;
  User user;
  final CategoriesProvider _categoriesProvider = CategoriesProvider();
  final PalletsProvider _productsProvider = PalletsProvider();
  final SubCategoriesProvider _subCategoriesProvider = SubCategoriesProvider();


  List<Category> categories = [];
  List<SubCategory> subcategories = [];
  String idCategory;//ALMACENAR EL ID DE LA CATEGORIA SELECCIONADA
  String idSubCategory;

  Timer searchOnStoppedTyping;
  String productName = '';
  String subcategoryName = '';
  String categoryName = '';
  String option;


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
    subcategories = await _subCategoriesProvider.getBySubCategory(idCategory);
    refresh();

  }

  void getSubCategories() async {
    subcategories = await _subCategoriesProvider.getAll();
    refresh();

  }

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
      return await _productsProvider.getBySubcategory(idSubcategory);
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

  void goToContactPage() {
    Navigator.pushNamed(context, 'client/contact');
  }

  void openBottomSheet(Pallet pallet) {
    showMaterialModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),),
        context: context,
        builder: (context) => UserPalletsDetailPage(pallet: pallet,)
    );
  }
}